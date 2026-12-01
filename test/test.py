# SPDX-License-Identifier: Apache-2.0
import math
import os
import wave
import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles, FallingEdge, RisingEdge
from cocotb.utils import get_sim_time
PERIODE_PS = 20344
CYCLES_PAR_TRAME = 1024
FE = 48000
DOSSIER_SORTIE = os.path.join(os.path.dirname(__file__), 'output')

def signe(mot, bits):
    return mot - (1 << bits) if mot & 1 << bits - 1 else mot

class DecodeurI2S:

    def __init__(self, dut):
        self.dut = dut
        (self.gauche, self.droite) = ([], [])
        self.erreurs = []
        self.actif = True

    async def tourner(self):
        (mot, nb, lr_prec) = (0, 0, None)
        while self.actif:
            await RisingEdge(self.dut.bclk)
            (lr, bit) = (int(self.dut.lrclk.value), int(self.dut.sd.value))
            mot = (mot << 1 | bit) & 4294967295
            nb += 1
            if lr_prec is not None and lr != lr_prec:
                if nb == 32:
                    (self.gauche if lr_prec == 0 else self.droite).append(signe(mot, 32))
                elif self.gauche or self.droite:
                    self.erreurs.append(f'mot de {nb} bits au lieu de 32')
                (mot, nb) = (0, 0)
            lr_prec = lr

def ecrire_wav(nom, gauche, droite):
    os.makedirs(DOSSIER_SORTIE, exist_ok=True)
    chemin = os.path.join(DOSSIER_SORTIE, nom)
    with wave.open(chemin, 'wb') as w:
        w.setnchannels(2)
        w.setsampwidth(3)
        w.setframerate(FE)
        donnees = bytearray()
        for (g, d) in zip(gauche, droite):
            for v in (g >> 8, d >> 8):
                donnees += (v & 16777215).to_bytes(3, 'little')
        w.writeframes(bytes(donnees))
    return chemin

async def demarrer(dut, voix):
    cocotb.start_soon(Clock(dut.clk, PERIODE_PS, unit='ps').start())
    dut.ena.value = 1
    dut.ui_in.value = 48 if voix else 0
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1

@cocotb.test()
async def test_format_i2s(dut):
    await demarrer(dut, voix=True)
    await ClockCycles(dut.clk, 3 * CYCLES_PAR_TRAME)
    await FallingEdge(dut.lrclk)
    t0 = get_sim_time('ps')
    await FallingEdge(dut.lrclk)
    t1 = get_sim_time('ps')
    assert t1 - t0 == CYCLES_PAR_TRAME * PERIODE_PS, f'période de LRCLK : {(t1 - t0) / PERIODE_PS} cycles'
    for (signal, attendu) in ((dut.bclk, 16), (dut.mclk, 4)):
        await RisingEdge(signal)
        t0 = get_sim_time('ps')
        await RisingEdge(signal)
        assert get_sim_time('ps') - t0 == attendu * PERIODE_PS, f'période de {signal._name}'
    for _ in range(200):
        await RisingEdge(dut.clk)
        (bclk_avant, lr_avant, sd_avant) = (int(dut.bclk.value), int(dut.lrclk.value), int(dut.sd.value))
        await RisingEdge(dut.clk)
        if int(dut.lrclk.value) != lr_avant or int(dut.sd.value) != sd_avant:
            assert bclk_avant == 1 and int(dut.bclk.value) == 0, 'LRCLK ou SD change hors du front descendant de BCLK'
    dut._log.info('format I2S correct : BCLK 3,072 MHz, LRCLK 48 kHz, MCLK 12,288 MHz')

@cocotb.test()
async def test_silence(dut):
    await demarrer(dut, voix=False)
    dec = DecodeurI2S(dut)
    cocotb.start_soon(dec.tourner())
    await ClockCycles(dut.clk, 20 * CYCLES_PAR_TRAME)
    dec.actif = False
    assert not dec.erreurs, dec.erreurs[:5]
    assert len(dec.gauche) >= 18, f'seulement {len(dec.gauche)} trames'
    assert all((v == 0 for v in dec.gauche + dec.droite)), 'son en sortie alors que le moteur de voix est coupé'
import modele_voix as MV

@cocotb.test()
async def test_voix_d038(dut):
    duree_ms = float(os.environ.get('DUREE_MS', '5' if os.environ.get('GATES') == 'yes' else '20'))
    n_trames = int(duree_ms * FE / 1000)
    cocotb.start_soon(Clock(dut.clk, PERIODE_PS, unit='ps').start())
    dut.ena.value = 1
    dut.ui_in.value = 48
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    dec = DecodeurI2S(dut)
    cocotb.start_soon(dec.tourner())
    await ClockCycles(dut.clk, (n_trames + 2) * CYCLES_PAR_TRAME)
    dec.actif = False
    assert not dec.erreurs, dec.erreurs[:5]
    n = min(len(dec.gauche), len(dec.droite))
    chemin = ecrire_wav('voix_d038.wav', dec.gauche[:n], dec.droite[:n])
    g = [v >> 8 for v in dec.gauche[:n]]
    d = [v >> 8 for v in dec.droite[:n]]
    debut = next((i for i in range(n) if g[i] != 0 or d[i] != 0), None)
    assert debut is not None, 'la voix ne produit aucun son'
    nb = n // MV.K + 4
    (mg, md) = MV.rendre(MV.grains_scene(MV.SCENE, nb // MV.F + 2), nb)
    k = next((i for i in range(len(mg)) if mg[i] != 0 or md[i] != 0))
    faux = [i for i in range(debut, n) if k + i - debut >= len(mg) or g[i] != mg[k + i - debut] or d[i] != md[k + i - debut]]
    assert not faux, f"{len(faux)} échantillons différents du modèle sur {n - debut}, le premier à l'indice {faux[0]} (modèle {k + faux[0] - debut}) : circuit {g[faux[0]]}, {d[faux[0]]} ; modèle {mg[k + faux[0] - debut]}, {md[k + faux[0] - debut]}"
    crete = max((abs(v) for v in g + d)) / (1 << 23)
    dut._log.info(f'voix D-038 : {n - debut} trames identiques au modèle (début à la trame {debut}, échantillon {k} du modèle) ; crête {20 * math.log10(crete):.1f} dBFS ; WAV : {chemin}')
(T_BASE, S0_BASE, S1_BASE) = (0, 2048, 3072)

def image_psram(pixels):
    mem = bytearray(4096)
    for k in range(MV.NPIX):
        r = pixels.get(k, MV.ENR_MUET)
        mem[T_BASE + 12 * k:T_BASE + 12 * k + 12] = r + r
        mem[S0_BASE + 6 * k:S0_BASE + 6 * k + 6] = r
        mem[S1_BASE + 6 * k:S1_BASE + 6 * k + 6] = r
    return mem

async def charger_psram(dut, mem):
    with open('psram_init.hex', 'w') as f:
        f.write('\n'.join((f'{x:02x}' for x in mem)) + '\n')
    dut.psram.charger.value = 1
    await ClockCycles(dut.clk, 2)
    dut.psram.charger.value = 0

def lire_psram(dut, adr, n):
    return bytes((int(dut.psram.mem[adr + i].value) for i in range(n)))

async def demarrer_psram(dut, mem):
    cocotb.start_soon(Clock(dut.clk, PERIODE_PS, unit='ps').start())
    dut.ena.value = 1
    dut.ui_in.value = 17
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 5)
    await charger_psram(dut, mem)
    await ClockCycles(dut.clk, 5)
    dut.rst_n.value = 1

async def envoyer_spi(dut, octets, demi=8):
    base = int(dut.ui_in.value) & ~7
    dut.ui_in.value = base | 1
    await ClockCycles(dut.clk, demi)
    dut.ui_in.value = base
    await ClockCycles(dut.clk, demi)
    for o in octets:
        for b in range(7, -1, -1):
            bit = o >> b & 1
            dut.ui_in.value = base | bit << 2
            await ClockCycles(dut.clk, demi)
            dut.ui_in.value = base | bit << 2 | 2
            await ClockCycles(dut.clk, demi)
    dut.ui_in.value = base
    await ClockCycles(dut.clk, demi)
    dut.ui_in.value = base | 1

@cocotb.test()
async def test_voix_psram(dut):
    duree_ms = float(os.environ.get('DUREE_MS', '5' if os.environ.get('GATES') == 'yes' else '20'))
    n_trames = int(duree_ms * FE / 1000)
    pixels = {k: MV.enregistrement(*MV.code_pixel(*px)) for (k, px) in enumerate(MV.SCENE)}
    await demarrer_psram(dut, image_psram(pixels))
    dec = DecodeurI2S(dut)
    cocotb.start_soon(dec.tourner())
    await ClockCycles(dut.clk, (n_trames + 2) * CYCLES_PAR_TRAME)
    dec.actif = False
    assert int(dut.psram_prete.value) == 1, "la PSRAM n'a pas été initialisée"
    assert int(dut.psram.erreurs.value) == 0, f'{int(dut.psram.erreurs.value)} erreurs vues par le modèle de PSRAM'
    assert not dec.erreurs, dec.erreurs[:5]
    n = min(len(dec.gauche), len(dec.droite))
    chemin = ecrire_wav('voix_psram.wav', dec.gauche[:n], dec.droite[:n])
    g = [v >> 8 for v in dec.gauche[:n]]
    d = [v >> 8 for v in dec.droite[:n]]
    debut = next((i for i in range(n) if g[i] != 0 or d[i] != 0), None)
    assert debut is not None, 'la voix ne produit aucun son'
    nb = n // MV.K + 4
    (mg, md) = MV.rendre(MV.grains_scene(MV.SCENE, nb // MV.F + 2, P=MV.NPIX), nb)
    k = next((i for i in range(len(mg)) if mg[i] != 0 or md[i] != 0))
    faux = [i for i in range(debut, n) if k + i - debut >= len(mg) or g[i] != mg[k + i - debut] or d[i] != md[k + i - debut]]
    assert not faux, f"{len(faux)} échantillons différents du modèle sur {n - debut}, le premier à l'indice {faux[0]} (modèle {k + faux[0] - debut}) : circuit {g[faux[0]]}, {d[faux[0]]} ; modèle {mg[k + faux[0] - debut]}, {md[k + faux[0] - debut]}"
    crete = max((abs(v) for v in g + d)) / (1 << 23)
    dut._log.info(f'voix PSRAM : {n - debut} trames identiques au modèle (début à la trame {debut}, échantillon {k} du modèle) ; crête {20 * math.log10(crete):.1f} dBFS ; CS bas au plus {float(dut.psram.duree_max.value):.0f} ns ; WAV : {chemin}')

@cocotb.test()
async def test_lien_spi(dut):
    await demarrer_psram(dut, image_psram({}))
    while int(dut.psram_prete.value) == 0:
        await ClockCycles(dut.clk, 256)
    await ClockCycles(dut.clk, 3 * 8192)
    r10 = MV.enregistrement(1234, 20, -3, 7, 40, 2)
    await envoyer_spi(dut, bytes([2, 10]) + r10)
    await ClockCycles(dut.clk, 4 * 8192)
    for adr in (T_BASE + 120, T_BASE + 126, S0_BASE + 60, S1_BASE + 60):
        assert lire_psram(dut, adr, 6) == r10, f'écriture immédiate absente à {adr:03x}h'
    dut._log.info('commande 02h : pixel 10 écrit dans T (R0, R1), S0 et S1')
    if os.environ.get('GATES') == 'yes':
        return
    while int(dut.trame_imp.value) == 0:
        await ClockCycles(dut.clk, 64)
    while int(dut.trame_imp.value) == 1:
        await ClockCycles(dut.clk, 64)
    r11 = MV.enregistrement(4321, 30, 5, -9, 63, 3)
    await envoyer_spi(dut, bytes([1, 11]) + r11)
    await ClockCycles(dut.clk, 2 * 8192)
    (s0, s1) = (lire_psram(dut, S0_BASE + 66, 6), lire_psram(dut, S1_BASE + 66, 6))
    assert (s0 == r11) != (s1 == r11), "commande 01h : l'enregistrement doit être dans une seule zone S"
    par = 0 if s0 == r11 else 1
    assert lire_psram(dut, T_BASE + 132 + 6 * par, 6) == MV.ENR_MUET, 'recopie trop tôt'
    while int(dut.trame_imp.value) == 0:
        await ClockCycles(dut.clk, 64)
    await ClockCycles(dut.clk, 20 * 8192)
    assert lire_psram(dut, T_BASE + 132 + 6 * par, 6) == r11, 'commande 01h : pas de recopie dans T'
    assert lire_psram(dut, T_BASE + 132 + 6 * (1 - par), 6) == MV.ENR_MUET, 'recopie dans la mauvaise moitié de T'
    assert int(dut.psram.erreurs.value) == 0
    dut._log.info(f'commande 01h : pixel 11 rangé dans S{par}, recopié dans T[11][{par}] au lancement')

@cocotb.test()
async def test_voix_psram_recopie(dut):
    duree_ms = float(os.environ.get('DUREE_MS', '5' if os.environ.get('GATES') == 'yes' else '80'))
    n_trames = int(duree_ms * FE / 1000)
    scene_b = [(f * 1.5, A, ild, itd, p, (tb + 1) % 4) for (f, A, ild, itd, p, tb) in MV.SCENE]
    ra = {k: MV.enregistrement(*MV.code_pixel(*px)) for (k, px) in enumerate(MV.SCENE)}
    rb = {k: MV.enregistrement(*MV.code_pixel(*px)) for (k, px) in enumerate(scene_b)}
    mem = image_psram(ra)
    for (k, r) in rb.items():
        mem[S1_BASE + 6 * k:S1_BASE + 6 * k + 6] = r
    await demarrer_psram(dut, mem)
    dec = DecodeurI2S(dut)
    cocotb.start_soon(dec.tourner())
    await ClockCycles(dut.clk, (n_trames + 2) * CYCLES_PAR_TRAME)
    dec.actif = False
    assert int(dut.psram.erreurs.value) == 0
    assert not dec.erreurs, dec.erreurs[:5]
    n = min(len(dec.gauche), len(dec.droite))
    chemin = ecrire_wav('voix_psram_recopie.wav', dec.gauche[:n], dec.droite[:n])
    g = [v >> 8 for v in dec.gauche[:n]]
    d = [v >> 8 for v in dec.droite[:n]]
    debut = next((i for i in range(n) if g[i] != 0 or d[i] != 0))
    nb = n // MV.K + 4
    gr = []
    for fr in range(nb // MV.F + 2):
        sc = MV.SCENE if fr % 2 == 0 else scene_b
        for (k, px) in enumerate(sc):
            gr.append(MV.Grain((1 + fr * MV.F + MV.decalage(k, MV.NPIX)) * MV.K, *MV.code_pixel(*px)))
    (mg, md) = MV.rendre(gr, nb)
    k = next((i for i in range(len(mg)) if mg[i] != 0 or md[i] != 0))
    faux = [i for i in range(debut, n) if k + i - debut >= len(mg) or g[i] != mg[k + i - debut] or d[i] != md[k + i - debut]]
    assert not faux, f"{len(faux)} échantillons différents du modèle sur {n - debut}, le premier à l'indice {faux[0]} (modèle {k + faux[0] - debut}, frame {(k + faux[0] - debut) // (MV.F * MV.K)})"
    dut._log.info(f'recopie : {n - debut} trames identiques au modèle (frames paires A, impaires B recopiées de S1) ; WAV : {chemin}')
