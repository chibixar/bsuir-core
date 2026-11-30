#!/usr/bin/env python3
"""Независимая проверка ТР1 (часть 1), шифр 562201-25: узловой метод на Python
(без формул документа) и сравнение с ответами кафедры.

Запуск: python3 examples/toec-tr1-verify.py
"""
from fractions import Fraction as F

# Карточка 562201-25: ветвь -> (начало, конец, R, E, J); E и J направлены от начала к концу
CARD = {
    1: (1, 3, 770, 100, 0),
    2: (3, 6, 920, 500, 0),
    3: (6, 2, 190, 0, 0),
    4: (2, 5, 150, 0, 0),
    5: (5, 4, 540, 200, 9),
    6: (4, 1, 990, 0, 4),
    7: (3, 5, 470, 0, 0),
}
# Ответы кафедры (562201тр1ч1о)
OFFICIAL = dict(
    I=[3.503, 1.241, 1.241, 1.241, -5.497, -0.497, 2.262],
    Uxx=-1313.410, Rg=1652.3, U12=3474.410, P=30355.400,
)
MEG_BRANCH, NODES_U = 6, (1, 2)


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

# МЭГ: Uxx = V_нач - V_кон при снятых R и E ветви (J остаётся)
s6, e6, R6, E6, J6 = CARD[MEG_BRANCH]
Vx = solve(CARD, open_branch=MEG_BRANCH)
Uxx = Vx[s6] - Vx[e6]
# Rg: E=0, J разорваны, ветвь снята; 1 А через зажимы
card0 = {k: (s, e, R, 0, 0) for k, (s, e, R, E, J) in CARD.items()}
Vg = solve(card0, open_branch=MEG_BRANCH, test=(s6, e6, F(1)))
Rg = Vg[e6] - Vg[s6]
I6_meg = (Uxx + E6) / (Rg + R6)

checks = []
for k in range(1, 8):
    checks.append((f"I{k}", float(I[k]), OFFICIAL["I"][k - 1], 0.0005))
checks += [
    ("Uxx", float(Uxx), OFFICIAL["Uxx"], 0.0005),
    ("Rg", float(Rg), OFFICIAL["Rg"], 0.05),
    ("U12", float(U12), OFFICIAL["U12"], 0.005),   # в ответах кафедры 2 знака
    ("P", float(P_src), OFFICIAL["P"], 0.05),       # в ответах кафедры 1 знак
    ("I6 МЭГ = I6", float(I6_meg), OFFICIAL["I"][5], 0.0005),
]
ok = True
for name, got, off, tol in checks:
    good = abs(got - off) <= tol
    ok &= good
    print(f"{name:12s} расчёт {got:14.6f}  ответ {off:12.3f}  {'OK' if good else 'РАСХОЖДЕНИЕ'}")
print(f"P_ист - P_пр = {float(P_src - P_load):.2e}")
print(f"KCL узел 3: I1 - I2 - I7 = {float(I[1] - I[2] - I[7]):.2e}")
print("ВСЁ СОВПАЛО" if ok else "ЕСТЬ РАСХОЖДЕНИЯ")
raise SystemExit(0 if ok else 1)
