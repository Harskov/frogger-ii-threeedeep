#!/usr/bin/env python3
"""a52asm.py — the Atari 5200 pack's assembler: 6502 source in ca65's syntax, assembled by ca65's rules.

    python3 a52asm.py FILE [-I DIR]... [--out FILE] [--json]
    python3 a52asm.py --disasm FILE --org ADDR [--json]           every instruction of a raw image, one per line

The source is the subset of ca65's syntax a disassembly needs, and every line of it means what it means to ca65 2.19:
labels (`name:`), cheap local labels (`@name:`, scoped between two ordinary labels), equates (`name = expr`, `name := expr`),
the 56 official 6502 instructions in every addressing mode (`#expr`, `expr`, `expr,x`, `expr,y`, `(expr,x)`, `(expr),y`,
`(expr)`, `a`), the address-size prefixes `a:` and `z:`, and the directives .setcpu "6502", .org, .byte/.byt, .word/.addr,
.dbyt, .lobytes, .hibytes, .res, .incbin "file"[,start[,size]], .include "file", .assert expr, error|warning[, "text"] and
.segment (accepted and ignored: one segment). Expressions take $hex, %binary, decimal and 'c' numbers, symbols, `*` (the
address of the line), the unary operators - + ~ ! < (low byte) > (high byte) ^ (bank byte), and ca65's binary operators by
its precedence (* / & ^ << >>, then + - |, then = <> < > <= >=, then &&, then ||).

The address size follows ca65's rule: an operand whose value is known when its line is read (every symbol in it defined on an
earlier line) and is below $100 takes the zero-page form when the instruction has one; anything else, a forward reference
included, takes the absolute form; `a:` forces absolute and `z:` zero page. A disassembly therefore writes `a:` where the
original used an absolute instruction on a zero-page address. Exit 0 assembled, 1 an error (file:line: text), 2 usage.
The same file is the public tree's tools/a52asm.py (Python's standard library only).
"""
import argparse
import json
import re
import sys
from pathlib import Path

VERSION = 1

# mode -> operand bytes
MODE_SIZE = {"imp": 0, "acc": 0, "imm": 1, "zp": 1, "zpx": 1, "zpy": 1, "abs": 2, "absx": 2, "absy": 2, "ind": 2, "indx": 1, "indy": 1, "rel": 1}
_ALU = ("imm", "zp", "zpx", "abs", "absx", "absy", "indx", "indy")
_RMW = ("acc", "zp", "zpx", "abs", "absx")


def _alu(*codes):
    return dict(zip(_ALU, codes))


def _rmw(*codes):
    return dict(zip(_RMW, codes))


OPCODES = {
    "adc": _alu(0x69, 0x65, 0x75, 0x6D, 0x7D, 0x79, 0x61, 0x71),
    "and": _alu(0x29, 0x25, 0x35, 0x2D, 0x3D, 0x39, 0x21, 0x31),
    "cmp": _alu(0xC9, 0xC5, 0xD5, 0xCD, 0xDD, 0xD9, 0xC1, 0xD1),
    "eor": _alu(0x49, 0x45, 0x55, 0x4D, 0x5D, 0x59, 0x41, 0x51),
    "lda": _alu(0xA9, 0xA5, 0xB5, 0xAD, 0xBD, 0xB9, 0xA1, 0xB1),
    "ora": _alu(0x09, 0x05, 0x15, 0x0D, 0x1D, 0x19, 0x01, 0x11),
    "sbc": _alu(0xE9, 0xE5, 0xF5, 0xED, 0xFD, 0xF9, 0xE1, 0xF1),
    "sta": {"zp": 0x85, "zpx": 0x95, "abs": 0x8D, "absx": 0x9D, "absy": 0x99, "indx": 0x81, "indy": 0x91},
    "asl": _rmw(0x0A, 0x06, 0x16, 0x0E, 0x1E),
    "lsr": _rmw(0x4A, 0x46, 0x56, 0x4E, 0x5E),
    "rol": _rmw(0x2A, 0x26, 0x36, 0x2E, 0x3E),
    "ror": _rmw(0x6A, 0x66, 0x76, 0x6E, 0x7E),
    "dec": {"zp": 0xC6, "zpx": 0xD6, "abs": 0xCE, "absx": 0xDE},
    "inc": {"zp": 0xE6, "zpx": 0xF6, "abs": 0xEE, "absx": 0xFE},
    "bit": {"zp": 0x24, "abs": 0x2C},
    "cpx": {"imm": 0xE0, "zp": 0xE4, "abs": 0xEC},
    "cpy": {"imm": 0xC0, "zp": 0xC4, "abs": 0xCC},
    "ldx": {"imm": 0xA2, "zp": 0xA6, "zpy": 0xB6, "abs": 0xAE, "absy": 0xBE},
    "ldy": {"imm": 0xA0, "zp": 0xA4, "zpx": 0xB4, "abs": 0xAC, "absx": 0xBC},
    "stx": {"zp": 0x86, "zpy": 0x96, "abs": 0x8E},
    "sty": {"zp": 0x84, "zpx": 0x94, "abs": 0x8C},
    "jmp": {"abs": 0x4C, "ind": 0x6C},
    "jsr": {"abs": 0x20},
    "bcc": {"rel": 0x90}, "bcs": {"rel": 0xB0}, "beq": {"rel": 0xF0}, "bmi": {"rel": 0x30},
    "bne": {"rel": 0xD0}, "bpl": {"rel": 0x10}, "bvc": {"rel": 0x50}, "bvs": {"rel": 0x70},
    "brk": {"imp": 0x00}, "clc": {"imp": 0x18}, "cld": {"imp": 0xD8}, "cli": {"imp": 0x58}, "clv": {"imp": 0xB8},
    "dex": {"imp": 0xCA}, "dey": {"imp": 0x88}, "inx": {"imp": 0xE8}, "iny": {"imp": 0xC8}, "nop": {"imp": 0xEA},
    "pha": {"imp": 0x48}, "php": {"imp": 0x08}, "pla": {"imp": 0x68}, "plp": {"imp": 0x28}, "rti": {"imp": 0x40},
    "rts": {"imp": 0x60}, "sec": {"imp": 0x38}, "sed": {"imp": 0xF8}, "sei": {"imp": 0x78}, "tax": {"imp": 0xAA},
    "tay": {"imp": 0xA8}, "tsx": {"imp": 0xBA}, "txa": {"imp": 0x8A}, "txs": {"imp": 0x9A}, "tya": {"imp": 0x98},
}
DECODE = {code: (mn, mode) for mn, modes in OPCODES.items() for mode, code in modes.items()}
ZP_OF = {"abs": "zp", "absx": "zpx", "absy": "zpy"}
BRANCHES = {mn for mn, m in OPCODES.items() if "rel" in m}


class AsmError(Exception):
    def __init__(self, msg, path=None, line=None):
        super().__init__(msg)
        self.msg, self.path, self.line = msg, path, line

    def __str__(self):
        return f"{self.path}:{self.line}: {self.msg}" if self.path else self.msg


class Undefined(Exception):
    pass


# ---------------------------------------------------------------------------------------------------------------- expressions

TOKEN = re.compile(r"\s*(?:(?P<num>\$[0-9A-Fa-f]+|%[01]+|\d+)|(?P<chr>'.')|(?P<id>@?[A-Za-z_][A-Za-z0-9_]*)"
                   r"|(?P<op><<|>>|<=|>=|<>|&&|\|\||[-+*/&|^~!<>=()]))")


def tokenize(text):
    out, i, text = [], 0, text.rstrip()
    while i < len(text):
        m = TOKEN.match(text, i)
        if not m or m.end() == i:
            raise AsmError(f"cannot read the expression at {text[i:]!r}")
        i = m.end()
        if m.group("num"):
            s = m.group("num")
            out.append(("n", int(s[1:], 16) if s[0] == "$" else int(s[1:], 2) if s[0] == "%" else int(s)))
        elif m.group("chr"):
            out.append(("n", ord(m.group("chr")[1])))
        elif m.group("id"):
            out.append(("id", m.group("id")))
        else:
            out.append(("op", m.group("op")))
    return out


class Expr:
    """A parsed expression; `value(lookup)` evaluates it (lookup(name) returns an int or raises Undefined)."""
    LEVELS = ((("||",), lambda a, b: int(bool(a) or bool(b))),
              (("&&",), lambda a, b: int(bool(a) and bool(b))),
              (("=", "<>", "<", ">", "<=", ">="), None),
              (("+", "-", "|"), None),
              (("*", "/", "&", "^", "<<", ">>"), None))
    BIN = {"||": lambda a, b: int(bool(a) or bool(b)), "&&": lambda a, b: int(bool(a) and bool(b)),
           "=": lambda a, b: int(a == b), "<>": lambda a, b: int(a != b), "<": lambda a, b: int(a < b), ">": lambda a, b: int(a > b),
           "<=": lambda a, b: int(a <= b), ">=": lambda a, b: int(a >= b), "+": lambda a, b: a + b, "-": lambda a, b: a - b,
           "|": lambda a, b: a | b, "*": lambda a, b: a * b, "&": lambda a, b: a & b, "^": lambda a, b: a ^ b,
           "<<": lambda a, b: a << b, ">>": lambda a, b: a >> b, "/": lambda a, b: int(a / b) if b else _div0()}

    def __init__(self, text):
        self.text = text
        self.toks = tokenize(text)
        if not self.toks:
            raise AsmError("an empty expression")
        self.i = 0
        self.tree = self._level(0)
        if self.i != len(self.toks):
            raise AsmError(f"unexpected {self.toks[self.i][1]!r} in {text!r}")

    def _peek(self):
        return self.toks[self.i] if self.i < len(self.toks) else (None, None)

    def _level(self, k):
        if k == len(self.LEVELS):
            return self._unary()
        ops = self.LEVELS[k][0]
        left = self._level(k + 1)
        while self._peek()[0] == "op" and self._peek()[1] in ops:
            op = self._peek()[1]
            self.i += 1
            left = ("bin", op, left, self._level(k + 1))
        return left

    def _unary(self):
        kind, v = self._peek()
        if kind == "op" and v in ("-", "+", "~", "!", "<", ">", "^"):
            self.i += 1
            return ("un", v, self._unary())
        return self._primary()

    def _primary(self):
        kind, v = self._peek()
        if kind is None:
            raise AsmError(f"the expression {self.text!r} ends early")
        self.i += 1
        if kind == "n":
            return ("n", v)
        if kind == "id":
            return ("id", v)
        if v == "*":
            return ("pc",)
        if v == "(":
            e = self._level(0)
            if self._peek() != ("op", ")"):
                raise AsmError(f"a missing ')' in {self.text!r}")
            self.i += 1
            return e
        raise AsmError(f"unexpected {v!r} in {self.text!r}")

    def symbols(self, node=None):
        node = self.tree if node is None else node
        if node[0] == "id":
            return {node[1]}
        if node[0] == "un":
            return self.symbols(node[2])
        if node[0] == "bin":
            return self.symbols(node[2]) | self.symbols(node[3])
        return set()

    def value(self, lookup, pc=None):
        return self._ev(self.tree, lookup, pc)

    def _ev(self, n, lookup, pc):
        t = n[0]
        if t == "n":
            return n[1]
        if t == "id":
            return lookup(n[1])
        if t == "pc":
            if pc is None:
                raise Undefined("*")
            return pc
        if t == "un":
            v = self._ev(n[2], lookup, pc)
            return {"-": -v, "+": v, "~": ~v, "!": int(not v), "<": v & 0xFF, ">": (v >> 8) & 0xFF, "^": (v >> 16) & 0xFF}[n[1]]
        return self.BIN[n[1]](self._ev(n[2], lookup, pc), self._ev(n[3], lookup, pc))


def _div0():
    raise AsmError("a division by zero")


# ---------------------------------------------------------------------------------------------------------------- lines

LABEL = re.compile(r"^(?P<name>@?[A-Za-z_][A-Za-z0-9_]*):")
EQUATE = re.compile(r"^(?P<name>[A-Za-z_][A-Za-z0-9_]*)\s*:?=\s*(?P<expr>.+)$")
STATEMENT = re.compile(r"^(?P<op>\.?[A-Za-z][A-Za-z0-9_]*)\b\s*(?P<rest>.*)$")


def strip_comment(line):
    out, q = [], None
    for ch in line:
        if q:
            out.append(ch)
            if ch == q:
                q = None
        elif ch in "\"'":
            q = ch
            out.append(ch)
        elif ch == ";":
            break
        else:
            out.append(ch)
    return "".join(out).rstrip()


def split_args(text):
    """Comma-separated arguments, a "string" kept whole."""
    out, cur, q, depth = [], [], None, 0
    for ch in text:
        if q:
            cur.append(ch)
            if ch == q:
                q = None
            continue
        if ch == '"':
            q = ch
        elif ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        if ch == "," and depth == 0:
            out.append("".join(cur).strip())
            cur = []
            continue
        cur.append(ch)
    if cur or out:
        out.append("".join(cur).strip())
    return out


def parse_operand(mn, text):
    """(mode, Expr or None, size prefix 'a'|'z'|None) of an instruction's operand, before the zero-page decision."""
    text = text.strip()
    modes = OPCODES[mn]
    if not text or text.lower() == "a":
        if "acc" in modes:
            return "acc", None, None
        if "imp" in modes and not text:
            return "imp", None, None
        raise AsmError(f"{mn} needs an operand")
    if "imp" in modes:
        raise AsmError(f"{mn} takes no operand")
    if text.startswith("#"):
        return "imm", Expr(text[1:]), None
    if mn in BRANCHES:
        return "rel", Expr(text), None
    prefix = None
    m = re.match(r"^([az]):(.*)$", text, re.I)
    if m:
        prefix, text = m.group(1).lower(), m.group(2).strip()
    if text.startswith("("):
        depth, close = 0, None
        for i, ch in enumerate(text):
            depth += ch == "("
            depth -= ch == ")"
            if depth == 0:
                close = i
                break
        if close is None:
            raise AsmError(f"a missing ')' in {text!r}")
        inner, after = text[1:close].strip(), text[close + 1:].strip()
        if re.fullmatch(r",\s*[yY]", after):
            return "indy", Expr(inner), prefix
        if not after:
            m2 = re.match(r"^(.*),\s*[xX]$", inner)
            if m2:
                return "indx", Expr(m2.group(1)), prefix
            return "ind", Expr(inner), prefix
    m = re.match(r"^(.*?),\s*([xXyY])$", text)
    if m:
        return ("absx" if m.group(2).lower() == "x" else "absy"), Expr(m.group(1)), prefix
    return "abs", Expr(text), prefix


class Line:
    __slots__ = ("path", "no", "label", "kind", "op", "args", "mode", "expr", "prefix", "addr", "size", "scope", "data")

    def __init__(self, path, no):
        self.path, self.no = path, no
        self.label = self.kind = self.op = self.mode = self.expr = self.prefix = self.data = None
        self.args = []
        self.addr = self.size = 0
        self.scope = ""


class Result:
    def __init__(self, data, origin, symbols, lines):
        self.data, self.origin, self.symbols, self.lines = bytes(data), origin, symbols, lines


class Assembler:
    def __init__(self, include_dirs=(), predefined=None):
        self.include_dirs = [Path(d) for d in include_dirs]
        self.syms = {}            # name -> int (labels and evaluated equates)
        self.equ = {}             # name -> (Expr, Line) not yet evaluated
        self.defined_at = {}      # name -> order of definition in pass 1
        for k, v in (predefined or {}).items():
            self.syms[k] = v
            self.defined_at[k] = -1

    # -- reading
    def read(self, path, text=None, depth=0):
        path = Path(path)
        if depth > 16:
            raise AsmError("includes nested more than 16 deep", str(path))
        if text is None:
            try:
                text = path.read_bytes().decode("utf-8")
            except (OSError, UnicodeDecodeError) as e:
                raise AsmError(f"cannot read {path}: {e}")
        out = []
        for no, raw in enumerate(text.splitlines(), 1):
            line = strip_comment(raw).strip()
            if not line:
                continue
            ln = Line(str(path), no)
            m = LABEL.match(line)
            if m:
                ln.label = m.group("name")
                line = line[m.end():].strip()
            if line:
                m = EQUATE.match(line)
                if m and not line.lower().startswith((".", )) and m.group("name").lower() not in OPCODES:
                    ln.kind, ln.op, ln.expr = "equ", m.group("name"), self._expr(m.group("expr"), ln)
                else:
                    m = STATEMENT.match(line)
                    if not m:
                        raise AsmError(f"cannot read {line!r}", ln.path, no)
                    op, rest = m.group("op").lower(), m.group("rest")
                    if op == ".include":
                        name = self._string(rest, ln)
                        if ln.label:
                            lab = Line(ln.path, no)
                            lab.label = ln.label
                            out.append(lab)
                        out += self.read(self._find(name, path, ln), depth=depth + 1)
                        continue
                    ln.op = op
                    if op.startswith("."):
                        ln.kind, ln.args = "dir", split_args(rest)
                    elif op in OPCODES:
                        ln.kind = "ins"
                        try:
                            ln.mode, ln.expr, ln.prefix = parse_operand(op, rest)
                        except AsmError as e:
                            raise AsmError(e.msg, ln.path, no)
                    else:
                        raise AsmError(f"unknown instruction or directive {m.group('op')!r}", ln.path, no)
            out.append(ln)
        return out

    def _expr(self, text, ln):
        try:
            return Expr(text)
        except AsmError as e:
            raise AsmError(e.msg, ln.path, ln.no)

    def _string(self, text, ln):
        m = re.fullmatch(r'\s*"([^"]*)"\s*', text)
        if not m:
            raise AsmError(f"a quoted file name is needed, not {text!r}", ln.path, ln.no)
        return m.group(1)

    def _find(self, name, from_path, ln):
        for d in [Path(from_path).parent] + self.include_dirs:
            p = d / name
            if p.is_file():
                return p
        if Path(name).is_absolute() and Path(name).is_file():
            return Path(name)
        raise AsmError(f"{name} not found (searched beside the file and in the include folders)", ln.path, ln.no)

    # -- symbols
    def key(self, name, scope):
        return f"{scope}{name}" if name.startswith("@") else name

    def lookup_known(self, scope, before):
        """A lookup that knows only the symbols defined before definition order `before` (the zero-page decision)."""
        def look(name):
            k = self.key(name, scope)
            if k in self.syms and self.defined_at.get(k, 0) < before:
                return self.syms[k]
            if k in self.equ and self.defined_at.get(k, 0) < before:
                return self._eval_equ(k, set(), before)
            raise Undefined(name)
        return look

    def lookup_all(self, scope):
        def look(name):
            k = self.key(name, scope)
            if k in self.syms:
                return self.syms[k]
            if k in self.equ:
                return self._eval_equ(k, set(), None)
            raise AsmError(f"undefined symbol {name!r}")
        return look

    def _eval_equ(self, k, seen, before):
        if k in seen:
            raise AsmError(f"the equate {k!r} refers to itself")
        expr, ln = self.equ[k]
        seen = seen | {k}

        def look(name):
            kk = self.key(name, ln.scope)
            if kk in self.syms and (before is None or self.defined_at.get(kk, 0) < before):
                return self.syms[kk]
            if kk in self.equ and (before is None or self.defined_at.get(kk, 0) < before):
                return self._eval_equ(kk, seen, before)
            if before is None:
                raise AsmError(f"undefined symbol {name!r}", ln.path, ln.no)
            raise Undefined(name)
        v = expr.value(look, ln.addr)
        if before is None:
            self.syms[k] = v
            del self.equ[k]
        return v

    def define(self, k, value, order, ln):
        if k in self.syms or k in self.equ:
            if self.defined_at.get(k) == -1:
                raise AsmError(f"{k!r} is defined twice (it is also given to the assembler)", ln.path, ln.no)
            raise AsmError(f"{k!r} is defined twice", ln.path, ln.no)
        self.syms[k] = value
        self.defined_at[k] = order

    # -- the passes
    def assemble(self, path, text=None):
        lines = self.read(path, text)
        pc, origin, scope = None, None, ""
        for order, ln in enumerate(lines):
            if ln.label and not ln.label.startswith("@"):
                scope = ln.label
            ln.scope = scope
            ln.addr = pc if pc is not None else 0
            try:
                if ln.label:
                    if pc is None:
                        raise AsmError("a label before the first .org")
                    self.define(self.key(ln.label, scope), pc, order, ln)
                if ln.kind == "equ":
                    k = ln.op
                    if k in self.syms or k in self.equ:
                        raise AsmError(f"{k!r} is defined twice")
                    self.equ[k] = (ln.expr, ln)
                    self.defined_at[k] = order
                    continue
                if ln.kind is None:
                    continue
                if ln.kind == "dir" and ln.op == ".org":
                    pc = self._const(ln, ln.args, order)
                    origin = pc if origin is None else origin
                    ln.addr = pc
                    continue
                if ln.kind == "dir" and ln.op in (".setcpu", ".segment", ".assert"):
                    if ln.op == ".setcpu" and [a.strip('"').lower() for a in ln.args] != ["6502"]:
                        raise AsmError(f".setcpu {' '.join(ln.args)}: only the 6502 is assembled")
                    continue
                if pc is None:
                    raise AsmError("code or data before the first .org")
                ln.size = self._size(ln, order)
                pc += ln.size
                if pc > 0x10000:
                    raise AsmError("past $FFFF")
            except AsmError as e:
                raise AsmError(e.msg, ln.path, ln.no) if e.path is None else e
        out = bytearray()
        for ln in lines:
            try:
                if ln.kind in ("ins", "dir") and ln.op not in (".org", ".setcpu", ".segment"):
                    b = self._emit(ln)
                    if len(b) != ln.size:
                        raise AsmError(f"the line's size changed between passes ({ln.size} then {len(b)})")
                    ln.data = b
                    out += b
                elif ln.kind == "equ" and ln.op in self.equ:
                    self._eval_equ(ln.op, set(), None)
            except AsmError as e:
                raise AsmError(e.msg, ln.path, ln.no) if e.path is None else e
        return Result(out, origin or 0, dict(self.syms), lines)

    def _const(self, ln, args, order):
        if len(args) != 1:
            raise AsmError(f"{ln.op} takes one value")
        try:
            return Expr(args[0]).value(self.lookup_known(ln.scope, order), ln.addr)
        except Undefined as e:
            raise AsmError(f"{ln.op} needs a value known here ({e} is defined later)")

    def _size(self, ln, order):
        if ln.kind == "ins":
            mode = ln.mode
            if mode in ("abs", "absx", "absy"):
                zp = ZP_OF[mode]
                if ln.prefix == "z":
                    if zp not in OPCODES[ln.op]:
                        raise AsmError(f"{ln.op} has no zero-page form for z:")
                    mode = zp
                elif ln.prefix != "a" and zp in OPCODES[ln.op]:
                    try:
                        v = ln.expr.value(self.lookup_known(ln.scope, order), ln.addr)
                        if 0 <= v < 0x100:
                            mode = zp
                    except Undefined:
                        pass
            elif mode in ("indx", "indy") and ln.prefix == "a":
                raise AsmError("a: on a zero-page indirect operand")
            if mode not in OPCODES[ln.op]:
                raise AsmError(f"{ln.op} has no {mode} addressing mode")
            ln.mode = mode
            return 1 + MODE_SIZE[mode]
        op, args = ln.op, ln.args
        if op in (".byte", ".byt"):
            return sum(len(a[1:-1]) if a.startswith('"') else 1 for a in args)
        if op in (".word", ".addr", ".dbyt"):
            return 2 * len(args)
        if op in (".lobytes", ".hibytes"):
            return len(args)
        if op == ".res":
            if not args or len(args) > 2:
                raise AsmError(".res count[, fill]")
            return self._const(ln, args[:1], order)
        if op == ".incbin":
            p, start, size = self._incbin(ln, order)
            return size
        raise AsmError(f"unknown directive {op}")

    def _incbin(self, ln, order):
        if not ln.args or len(ln.args) > 3:
            raise AsmError('.incbin "file"[, start[, size]]')
        p = self._find(self._string(ln.args[0], ln), ln.path, ln)
        total = p.stat().st_size
        start = self._const(ln, ln.args[1:2], order) if len(ln.args) > 1 else 0
        size = self._const(ln, ln.args[2:3], order) if len(ln.args) > 2 else total - start
        if start < 0 or size < 0 or start + size > total:
            raise AsmError(f".incbin {p.name}: {start}+{size} is past its {total} bytes")
        return p, start, size

    def _emit(self, ln):
        look = self.lookup_all(ln.scope)
        if ln.kind == "ins":
            code = OPCODES[ln.op][ln.mode]
            n = MODE_SIZE[ln.mode]
            if n == 0:
                return bytes([code])
            v = ln.expr.value(look, ln.addr)
            if ln.mode == "rel":
                off = v - (ln.addr + 2)
                if not -128 <= off <= 127:
                    raise AsmError(f"the branch target is {off} bytes away (-128 to 127)")
                return bytes([code, off & 0xFF])
            if n == 1:
                if not 0 <= v <= 0xFF:
                    raise AsmError(f"the value ${v & 0xFFFFFFFF:X} does not fit in a byte")
                return bytes([code, v])
            if not 0 <= v <= 0xFFFF:
                raise AsmError(f"the value ${v & 0xFFFFFFFF:X} does not fit in 16 bits")
            return bytes([code, v & 0xFF, v >> 8])
        op, args = ln.op, ln.args
        if op == ".assert":
            if len(args) < 2 or args[1].lower() not in ("error", "warning", "ldwarning", "lderror"):
                raise AsmError(".assert expr, error|warning[, \"text\"]")
            if not Expr(args[0]).value(look, ln.addr) and args[1].lower() in ("error", "lderror"):
                raise AsmError("assertion failed: " + (args[2].strip('"') if len(args) > 2 else args[0]))
            return b""
        out = bytearray()
        if op in (".byte", ".byt"):
            for a in args:
                if a.startswith('"'):
                    out += a[1:-1].encode("latin-1")
                    continue
                v = Expr(a).value(look, ln.addr)
                if not -128 <= v <= 0xFF:
                    raise AsmError(f"the value {a} does not fit in a byte")
                out.append(v & 0xFF)
        elif op in (".word", ".addr", ".dbyt"):
            for a in args:
                v = Expr(a).value(look, ln.addr)
                if not -0x8000 <= v <= 0xFFFF:
                    raise AsmError(f"the value {a} does not fit in 16 bits")
                v &= 0xFFFF
                out += bytes([v >> 8, v & 0xFF]) if op == ".dbyt" else bytes([v & 0xFF, v >> 8])
        elif op in (".lobytes", ".hibytes"):
            for a in args:
                v = Expr(a).value(look, ln.addr)
                out.append(v & 0xFF if op == ".lobytes" else (v >> 8) & 0xFF)
        elif op == ".res":
            fill = Expr(ln.args[1]).value(look, ln.addr) & 0xFF if len(ln.args) > 1 else 0
            out += bytes([fill]) * ln.size
        elif op == ".incbin":
            p, start, size = self._incbin(ln, 1 << 30)
            out += p.read_bytes()[start:start + size]
        return bytes(out)


def assemble(path, text=None, include_dirs=(), predefined=None):
    """Result(data, origin, symbols, lines) of a source file (or `text` read as that file)."""
    return Assembler(include_dirs, predefined).assemble(path, text)


# ---------------------------------------------------------------------------------------------------------------- decoding

def decode(data, i, base):
    """(mnemonic, mode, length, operand value) of the instruction at offset i, or None for a byte no official opcode starts."""
    if i >= len(data) or data[i] not in DECODE:
        return None
    mn, mode = DECODE[data[i]]
    n = MODE_SIZE[mode]
    if i + n >= len(data) + (0 if n else 1):
        return None
    if n == 0:
        return mn, mode, 1, None
    if n == 1:
        v = data[i + 1]
        if mode == "rel":
            v = (base + i + 2 + (v - 256 if v > 127 else v)) & 0xFFFF
        return mn, mode, 2, v
    return mn, mode, 3, data[i + 1] | data[i + 2] << 8


def fmt_operand(mn, mode, text):
    return {"imp": "", "acc": "a", "imm": f"#{text}", "zp": text, "abs": text, "zpx": f"{text},x", "absx": f"{text},x",
            "zpy": f"{text},y", "absy": f"{text},y", "ind": f"({text})", "indx": f"({text},x)", "indy": f"({text}),y", "rel": text}[mode]


def plain(mn, mode, v):
    """An instruction written with numbers only, the zero-page/absolute choice visible: the form the rows compare."""
    if v is None:
        return mn if mode == "imp" else f"{mn} a"
    w = 2 if mode in ("imm", "zp", "zpx", "zpy", "indx", "indy") else 4
    text = f"${v:0{w}X}"
    return f"{mn} {fmt_operand(mn, mode, text)}".rstrip()


def disasm_rows(data, base):
    """Every instruction of a byte string decoded from its start, an unknown byte as `.byte $xx`: what try and check compare."""
    rows, i = [], 0
    while i < len(data):
        d = decode(data, i, base)
        if d is None:
            rows.append(f".byte ${data[i]:02X}")
            i += 1
            continue
        mn, mode, n, v = d
        rows.append(plain(mn, mode, v))
        i += n
    return rows


def main():
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0], formatter_class=argparse.RawDescriptionHelpFormatter, epilog=__doc__)
    ap.add_argument("file", nargs="?")
    ap.add_argument("-I", dest="include", action="append", default=[])
    ap.add_argument("--out")
    ap.add_argument("--disasm")
    ap.add_argument("--org")
    ap.add_argument("--json", action="store_true")
    a = ap.parse_args()
    if a.disasm:
        if not a.org:
            print("--disasm needs --org ADDR", file=sys.stderr)
            return 2
        rows = disasm_rows(Path(a.disasm).read_bytes(), int(a.org, 0))
        print("\n".join(rows))
        return 0
    if not a.file:
        ap.print_usage(sys.stderr)
        return 2
    try:
        res = assemble(a.file, include_dirs=a.include)
    except AsmError as e:
        print(f"error: {e}")
        if a.json:
            print(json.dumps({"ok": False, "error": str(e)}))
        return 1
    if a.out:
        Path(a.out).write_bytes(res.data)
    print(f"assembled {len(res.data)} bytes at ${res.origin:04X}" + (f" -> {a.out}" if a.out else ""))
    if a.json:
        print(json.dumps({"ok": True, "origin": res.origin, "size": len(res.data)}))
    return 0


if __name__ == "__main__":
    sys.exit(main())
