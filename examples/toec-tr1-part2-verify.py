#!/usr/bin/env python3
"""Независимая проверка ТР1 (часть 2, синусоидальный ток), карточка 562101-25
(файл для группы «562201» на сайте кафедры содержит карточки 562101).
Узловой метод по всем 6 узлам, без формул документа; проверка KCL, KVL, баланса
мощностей и МЭГ (ветвь 4). Запуск: python3 examples/toec-tr1-part2-verify.py
"""
import cmath
import math

# ветвь -> (начало, конец, R, XL, XC, |E|, arg E, |J|, arg J); E и J направлены от начала к концу
CARD = {
    1: (6, 2, 0, 19, 0, 0, 0, 0, 0),
    2: (2, 1, 0, 67, 0, 0, 0, 0, 0),
    3: (1, 3, 61, 0, 92, 0, 0, 0, 0),
    4: (3, 5, 99, 0, 0, 0, 0, 0, 0),
    5: (5, 4, 0, 0, 59, 0, 0, 0, 0),
    6: (4, 6, 0, 29, 64, 0, 0, 6, 315),
    7: (2, 5, 47, 0, 0, 94, 36, 0, 0),
}
MEG = 4


def Z(b):
    return complex(b[2], b[3] - b[4])


def E(b):
    return cmath.rect(b[5], math.radians(b[6]))


def J(b):
    return cmath.rect(b[7], math.radians(b[8]))


def gauss(a, b):
    n = len(b)
    m = [row[:] + [b[i]] for i, row in enumerate(a)]
    for c in range(n):
        p = max(range(c, n), key=lambda r: abs(m[r][c]))
        m[c], m[p] = m[p], m[c]
        for r in range(n):
            if r != c:
                f = m[r][c] / m[c][c]
                m[r] = [x - f * y for x, y in zip(m[r], m[c])]
    return [m[i][n] / m[i][i] for i in range(n)]


def nodal(card, open_branch=None, no_e=False, no_j=False, inject=None):
    nodes = sorted({n for b in card.values() for n in b[:2]})
    ix = {n: i for i, n in enumerate(nodes)}
    n = len(nodes)
    G = [[0j] * n for _ in range(n)]
    r = [0j] * n
    for k, b in card.items():
        i, j = ix[b[0]], ix[b[1]]
        if k != open_branch:
            y = 1 / Z(b)
            e = 0 if no_e else E(b)
            G[i][i] += y; G[j][j] += y; G[i][j] -= y; G[j][i] -= y
            r[i] -= y * e; r[j] += y * e
        if not no_j and b[7]:
            r[i] -= J(b); r[j] += J(b)          # J: вытекает из начала, втекает в конец
    if inject:
        s, e, a = inject
        r[ix[e]] += a; r[ix[s]] -= a
    G[ix[5]] = [0j] * n; G[ix[5]][ix[5]] = 1; r[ix[5]] = 0   # узел 5 заземлён
    V = gauss(G, r)
    return {nd: V[ix[nd]] for nd in nodes}


def show(name, c):
    print(f"{name:6s} {abs(c):9.3f} /{math.degrees(cmath.phase(c)):8.2f}°   {c.real:9.3f} {c.imag:+9.3f}j")


V = nodal(CARD)
I = {k: (V[b[0]] - V[b[1]] + E(b)) / Z(b) for k, b in CARD.items()}
for k in I:
    show(f"I{k}", I[k])

ok = True


def check(name, err, tol=1e-9):
    global ok
    good = err < tol
    ok &= good
    print(f"{name:55s} {err:.2e} {'OK' if good else 'FAIL'}")


# KCL во всех узлах (J входит в баланс узлов)
for nd in sorted(V):
    s = 0j
    for k, b in CARD.items():
        if b[0] == nd:
            s -= I[k] + J(b)
        if b[1] == nd:
            s += I[k] + J(b)
    check(f"KCL узел {nd}", abs(s))

# KVL по контуру 5-4-6-2-5 (ветви 5, 1(6->2), 7 против, 7...): контур 2-1-3-5-2 и 5-4-6-2-5
loop_a = Z(CARD[2]) * I[2] + Z(CARD[3]) * I[3] + Z(CARD[4]) * I[4] - (Z(CARD[7]) * I[7] - E(CARD[7]))
check("KVL контур 2-1-3-5-2 (ветви 2,3,4,7)", abs(loop_a))
# контур 5-4-6-2-5: ветвь 6 с J параллельна — напряжение на ней Z6*I6
loop_b = Z(CARD[5]) * I[5] + Z(CARD[6]) * I[6] + Z(CARD[1]) * I[1] + (Z(CARD[7]) * I[7] - E(CARD[7]))
check("KVL контур 5-4-6-2-5 (ветви 5,6,1,7)", abs(loop_b))

# Баланс мощностей: S_ист = ΣE I* + Σ(V_конец - V_начало) J*; S_пр = ΣZ|I|²
S_src = sum(E(b) * I[k].conjugate() + (V[b[1]] - V[b[0]]) * J(b).conjugate() for k, b in CARD.items())
S_load = sum(Z(b) * abs(I[k]) ** 2 for k, b in CARD.items())
print(f"S_ист = {S_src.real:.3f} {S_src.imag:+.3f}j   S_пр = {S_load.real:.3f} {S_load.imag:+.3f}j")
check("баланс мощностей |S_ист - S_пр|", abs(S_src - S_load), 1e-8)

# МЭГ для ветви 4 (3->5): Uxx = V3 - V5 при снятой ветви (J6 остаётся)
b4 = CARD[MEG]
Vx = nodal(CARD, open_branch=MEG)
Uxx = Vx[b4[0]] - Vx[b4[1]]
V0 = nodal({k: (*b[:5], 0, 0, 0, 0) for k, b in CARD.items()}, open_branch=MEG,
           inject=(b4[0], b4[1], 1 + 0j))
Zg = V0[b4[1]] - V0[b4[0]]
I4_meg = (Uxx + E(b4)) / (Zg + Z(b4))
Ikz = Uxx / Zg
show("Uxx", Uxx); show("Zg", Zg); show("Ikz", Ikz); show("I4мэг", I4_meg)
check("МЭГ: |I4(МЭГ) - I4|", abs(I4_meg - I[4]))
print("ВСЁ СОШЛОСЬ" if ok else "ЕСТЬ РАСХОЖДЕНИЯ")
raise SystemExit(0 if ok else 1)
