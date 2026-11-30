#!/usr/bin/env python3
"""Независимая проверка ТР1 (часть 1), шифр 562201-24: узловой метод на Python
(без формул документа) и сравнение с ответами кафедры.

Запуск: python3 examples/toec-tr1-sorok-verify.py
"""
from fractions import Fraction as F

# Карточка 562201-25: ветвь -> (начало, конец, R, E, J); E и J направлены от начала к концу
CARD = {
    1: (2, 1, 630, 800, 0),
    2: (1, 3, 930, 0, 0),
    3: (3, 6, 880, 700, 8),
    4: (6, 4, 820, 0, 8),
    5: (4, 5, 610, 400, 0),
    6: (5, 2, 160, 0, 0),
    7: (1, 4, 240, 0, 0),
}
# Ответы кафедры (562201тр1ч1о, № 24)
OFFICIAL = dict(
    I=[1.479, 5.106, -2.894, -2.894, 1.479, 1.479, -3.627],
    Uxx=2395.820, Rg=1009.9, U12=1634.070, P=44704.100,
)
MEG_BRANCH, NODES_U = 5, (2, 6)   # МЭГ: ток в сопротивлении R5; U26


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


def solve(card, open_branch=None, keep_e=True, keep_j=True, test=None):
    """Узловые потенциалы; узел 1 заземлён. open_branch: ветвь без R и E (J остаётся).
    test=(s, e, A): внешний ток A, втекающий в узел e и вытекающий из узла s."""
    nodes = sorted({n for v in card.values() for n in v[:2]})
    ix = {n: i for i, n in enumerate(nodes)}
    n = len(nodes)
    G = [[F(0)] * n for _ in range(n)]
    rhs = [F(0)] * n
    for k, (s, e, R, E, J) in card.items():
        i, j = ix[s], ix[e]
        if k != open_branch:
            g = F(1, R)
            e_ = F(E) if keep_e else F(0)
            G[i][i] += g; G[j][j] += g; G[i][j] -= g; G[j][i] -= g
            rhs[i] -= g * e_; rhs[j] += g * e_
        if keep_j and J:
            rhs[i] -= J; rhs[j] += J
    if test:
        s, e, A = test
        rhs[ix[e]] += A; rhs[ix[s]] -= A
    G[0] = [F(1)] + [F(0)] * (n - 1); rhs[0] = F(0)   # узел 1 = 0 В
    V = gauss(G, rhs)
    return {nd: V[ix[nd]] for nd in nodes}


V = solve(CARD)
I = {k: (V[s] - V[e] + E) / R for k, (s, e, R, E, J) in CARD.items()}
U12 = V[NODES_U[0]] - V[NODES_U[1]]
P_load = sum(R * I[k] ** 2 for k, (s, e, R, E, J) in CARD.items())
# Мощность источников: E*I по ветвям + J * (V_конец - V_начало)
P_src = sum(E * I[k] + J * (V[e] - V[s]) for k, (s, e, R, E, J) in CARD.items())

# МЭГ «ток в сопротивлении R_k»: снимается только R_k, ЭДС ветви остаётся в генераторе.
# Uxx = V_нач - V_кон при снятых R и E ветви, плюс E ветви; Rg: E=0, J разорваны.
s6, e6, R6, E6, J6 = CARD[MEG_BRANCH]
Vx = solve(CARD, open_branch=MEG_BRANCH)
Uxx = Vx[s6] - Vx[e6] + E6
card0 = {k: (s, e, R, 0, 0) for k, (s, e, R, E, J) in CARD.items()}
Vg = solve(card0, open_branch=MEG_BRANCH, test=(s6, e6, F(1)))
Rg = Vg[e6] - Vg[s6]
I6_meg = Uxx / (Rg + R6)

checks = []
for k in range(1, 8):
    checks.append((f"I{k}", float(I[k]), OFFICIAL["I"][k - 1], 0.0005))
checks += [
    ("Uxx", float(Uxx), OFFICIAL["Uxx"], 0.005),   # в ответах кафедры 2 знака
    ("Rg", float(Rg), OFFICIAL["Rg"], 0.05),
    ("U26", float(U12), OFFICIAL["U12"], 0.005),   # в ответах кафедры 2 знака
    ("P", float(P_src), OFFICIAL["P"], 0.05),       # в ответах кафедры 1 знак
    ("I5 МЭГ = I5", float(I6_meg), OFFICIAL["I"][4], 0.0005),
]
ok = True
for name, got, off, tol in checks:
    good = abs(got - off) <= tol
    ok &= good
    print(f"{name:12s} расчёт {got:14.6f}  ответ {off:12.3f}  {'OK' if good else 'РАСХОЖДЕНИЕ'}")
print(f"P_ист - P_пр = {float(P_src - P_load):.2e}")
print(f"KCL узел 1: I1 - I2 - I7 = {float(I[1] - I[2] - I[7]):.2e}")
print("ВСЁ СОВПАЛО" if ok else "ЕСТЬ РАСХОЖДЕНИЯ")
raise SystemExit(0 if ok else 1)
