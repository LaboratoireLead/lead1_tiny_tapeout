# SPDX-License-Identifier: Apache-2.0
import math
K = 8
LOGK = 3
F = 198
NG = 2
LGRAIN = NG * F
LECH = LGRAIN * K
NPIX = 128
KT = 16
FT = 99
MONTEE = 18
NT = 64
BT = 14
SORTIE = 3
TIMBRES = ['sinus', 'triangle', 'scie2', 'verre']

def harmoniques(nom):
    if nom == 'sinus':
        return [(1, 1.0)]
    if nom == 'triangle':
        return [(1, 1.0)] + [(k, (-1 if (k - 1) // 2 % 2 else 1) / k ** 2) for k in range(3, 11, 2)]
    if nom == 'scie2':
        return [(1, 1.0)] + [(k, 1 / k ** 2) for k in range(2, 11)]
    if nom == 'verre':
        return [(1, 1.0), (5, 0.4), (7, 0.3), (9, 0.2)]
    raise ValueError(nom)

def forme(nom, x):
    return sum((a * math.sin(2 * math.pi * k * x) for (k, a) in harmoniques(nom)))
CRETE = max((max((abs(forme(n, i / 4096)) for i in range(4096))) for n in TIMBRES))
ECHELLE = (2 ** (BT - 1) - 1) / CRETE
TABLE = {n: [round(ECHELLE * forme(n, i / NT)) for i in range(NT)] for n in TIMBRES}
PENTE = {n: [TABLE[n][(i + 1) % NT] - TABLE[n][i] for i in range(NT)] for n in TIMBRES}

def enveloppe_perc(a, Fg=NG * FT, montee=MONTEE):
    r = Fg / 99
    (fin40, fin) = (90 * r, 95 * r)
    if a < 0 or a >= fin:
        return 0.0
    if a < montee:
        return 0.5 - 0.5 * math.cos(math.pi * a / montee)
    e = math.exp(-2 * math.log(10) / (fin40 - montee) * (a - montee))
    if a >= fin40:
        e *= 0.5 + 0.5 * math.cos(math.pi * (a - fin40) / (fin - fin40))
    return e

def gain_perc():
    L = FT * KT
    e1 = sum((enveloppe_perc(a / KT, FT) ** 2 for a in range(L)))
    en = sum((sum((enveloppe_perc((a + j * L) / KT, NG * FT) for j in range(NG))) ** 2 for a in range(L)))
    return math.sqrt(e1 / en)
GPERC = gain_perc()
PERC = [round(65535 * GPERC * enveloppe_perc(b)) for b in range(NG * FT + 1)]
TRI_K = round(65535 * 4096 / (LECH / 2))
LIN = [round(65535 * 2 ** (-j / 24)) for j in range(24)]

def lineaire(att):
    att = min(max(att, 0), 255)
    return LIN[att % 24] >> att // 24

def env_ech(a, p9):
    if a <= 0 or a >= LECH:
        return 0
    tri = min(min(a, LECH - a) * 331 >> 3, 65535)
    (b, fr) = (a >> 4, a & 15)
    perc = PERC[b] + ((PERC[b + 1] - PERC[b]) * fr >> 4)
    return tri + ((perc - tri) * p9 >> 8)

def p8_de_p6(p6):
    return p6 << 2 | p6 >> 4

class Grain:

    def __init__(self, debut, f16, att, ild2, tau2, p6, timbre):
        self.debut = debut
        (self.f16, self.att, self.ild2, self.tau2, self.timbre) = (f16, att, ild2, tau2, timbre)
        self.p8 = p8_de_p6(p6)

    def oreilles(self):
        (tg, td) = (max(-self.tau2, 0), max(self.tau2, 0))
        return [(self.att - self.ild2, tg), (self.att + self.ild2, td)]

def voix_bloc(g, oreille, nb, acc):
    (att, tau2) = g.oreilles()[oreille]
    t = tau2 >> 1
    if nb < g.debut or nb - g.debut >= LECH:
        return
    a0 = nb - g.debut - t
    p9 = g.p8 + (g.p8 >> 7)
    lin = lineaire(att)
    amp0 = lin * env_ech(a0, p9) >> 16
    amp1 = lin * env_ech(a0 + K, p9) >> 16
    (T, S) = (TABLE[TIMBRES[g.timbre]], PENTE[TIMBRES[g.timbre]])
    th = g.f16 * (2 * nb - tau2) << 7 & 16777215
    inc = g.f16 << 8
    for j in range(K):
        (i, fr) = (th >> 18, th >> 10 & 255)
        v = T[i] + (S[i] * fr >> 8)
        amp = amp0 + ((amp1 - amp0) * j >> LOGK)
        acc[j] += amp * v >> 8
        th = th + inc & 16777215

def sature24(x):
    return max(-(1 << 23), min((1 << 23) - 1, x))

def rendre(grains, nb_blocs):
    (g_out, d_out) = ([], [])
    for b in range(nb_blocs):
        nb = b * K
        accs = [[0] * K, [0] * K]
        for g in grains:
            for o in (0, 1):
                voix_bloc(g, o, nb, accs[o])
        g_out += [sature24(x >> SORTIE) for x in accs[0]]
        d_out += [sature24(x >> SORTIE) for x in accs[1]]
    return (g_out, d_out)
PAS_DB = 20 * math.log10(2) / 24

def code_pixel(f, A, ild_db, itd_us, p, timbre):
    f16 = round(f * 65536 / 48000)
    att = round(-20 * math.log10(max(A, 1e-06)) / PAS_DB)
    ild2 = round(ild_db / 2 / PAS_DB)
    tau2 = round(itd_us * 1e-06 * 48000 * 2)
    return (f16, att, ild2, tau2, round(63 * min(1, max(0, p))), timbre)

def enregistrement(f16, att, ild2, tau2, p6, timbre):
    return bytes([f16 & 255, f16 >> 8, att & 255, ild2 & 255, tau2 & 255, timbre << 6 | p6])
ENR_MUET = enregistrement(0, 255, 0, 0, 0, 0)

def decalage(k, P):
    return k * F // P

def grains_scene(pixels, nb_frames, bloc0=1, P=None):
    P = P or len(pixels)
    gr = []
    for fr in range(nb_frames):
        for (k, px) in enumerate(pixels):
            gr.append(Grain((bloc0 + fr * F + decalage(k, P)) * K, *code_pixel(*px)))
    return gr

def ecrire_verilog(chemin):

    def lit(x, l):
        return f"-{l}'sd{-x}" if x < 0 else f"{l}'sd{x}"
    o = ['// Fichier produit par test/modele_voix.py — ne pas modifier à la main.', '// SPDX-License-Identifier: Apache-2.0', '`default_nettype none', '']
    for n in TIMBRES:
        o += [f'module voix_rom_{n} (', '    input  wire [5:0] a,', '    output reg  signed [13:0] t,', '    output reg  signed [12:0] s', ');', '  always @(*) begin', '    case (a)']
        for i in range(NT):
            o.append(f"      6'd{i}: begin t = {lit(TABLE[n][i], 14)}; s = {lit(PENTE[n][i], 13)}; end")
        o += ["      default: begin t = 14'sd0; s = 13'sd0; end", '    endcase', '  end', 'endmodule', '']
    o += ['module voix_rom_perc (', '    input  wire [7:0] a,', '    output reg  [15:0] v', ');', '  always @(*) begin', '    case (a)']
    o += [f"      8'd{i}: v = 16'd{x};" for (i, x) in enumerate(PERC)]
    o += ["      default: v = 16'd0;", '    endcase', '  end', 'endmodule', '']
    o += ['module voix_rom_lin (', '    input  wire [4:0] a,', '    output reg  [15:0] v', ');', '  always @(*) begin', '    case (a)']
    o += [f"      5'd{i}: v = 16'd{x};" for (i, x) in enumerate(LIN)]
    o += ["      default: v = 16'd0;", '    endcase', '  end', 'endmodule', '']
    o += ["// Pixels d'essai (SCENE du modèle) : f16, att, ild2, tau2, p8, timbre, bloc de départ", 'module voix_pixels_essai (', '    input  wire [1:0] k,', '    output reg  [15:0] f16,', '    output reg  [7:0]  att,', '    output reg  signed [7:0] ild2,', '    output reg  signed [7:0] tau2,', '    output reg  [7:0]  p8,', '    output reg  [1:0]  timbre,', '    output reg  [7:0]  dec', ');', '  always @(*) begin', '    case (k)']
    for (k, px) in enumerate(SCENE):
        (f16, att, ild2, tau2, p6, tb) = code_pixel(*px)
        p8 = p8_de_p6(p6)
        o.append(f"      2'd{k}: begin f16 = 16'd{f16}; att = 8'd{att}; ild2 = {lit(ild2, 8)}; tau2 = {lit(tau2, 8)}; p8 = 8'd{p8}; timbre = 2'd{tb}; dec = 8'd{decalage(k, len(SCENE))}; end")
    o += ["      default: begin f16 = 16'd0; att = 8'd255; ild2 = 8'sd0; tau2 = 8'sd0; p8 = 8'd0; timbre = 2'd0; dec = 8'd0; end", '    endcase', '  end', 'endmodule', '']
    with open(chemin, 'w', encoding='utf-8') as f:
        f.write('\n'.join(o))
SCENE = [(440, 0.5, 6.0, 300, 0.0, 0), (550, 0.5, -4.0, -200, 0.4, 1), (660, 0.5, 0.0, 0, 1.0, 2), (880, 0.5, 10.0, 500, 0.7, 3)]
if __name__ == '__main__':
    import os
    import wave
    print(f'échelle des tables {ECHELLE:.1f} (crête {CRETE:.3f}) ; gain des traînes {GPERC:.4f} ; TRI_K {TRI_K}')
    for n in TIMBRES:
        print(f'  {n:8s} : |T| max {max((abs(x) for x in TABLE[n]))}, |pente| max {max((abs(x) for x in PENTE[n]))}')
    print(f'  PERC[0..3] {PERC[:4]}, PERC[18] {PERC[18]}, PERC[99] {PERC[99]}, PERC[189..191] {PERC[189:192]}')
    s = [env_ech(a, 0) + env_ech(a + F * K, 0) for a in range(1, F * K, 97)]
    print(f'  triangles superposés : de {min(s)} à {max(s)} (65 535 attendu)')
    ecrire_verilog(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', 'voix_tables.v'))
    print('tables du circuit : src/voix_tables.v')
    if os.environ.get('SANS_SON'):
        raise SystemExit
    gr = grains_scene(SCENE, 3 * 30 + 2)
    (g, d) = rendre(gr, 3 * 30 * F)
    racine = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
    chemin = os.path.join(racine, 'sons', 'verilog', 'E523_voix_D039_blocs8_scene_4_pixels_3s.wav')
    os.makedirs(os.path.dirname(chemin), exist_ok=True)
    with wave.open(chemin, 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(3)
        w.setframerate(48000)
        w.writeframes(b''.join(((x & 16777215).to_bytes(3, 'little') + (y & 16777215).to_bytes(3, 'little') for (x, y) in zip(g, d))))
    crete = max(max((abs(x) for x in g)), max((abs(x) for x in d)))
    print(f'son : {os.path.relpath(chemin, racine)} ; crête {crete} ({20 * math.log10(crete / 2 ** 23):.1f} dBFS)')
