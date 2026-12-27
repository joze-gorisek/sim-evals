# Strojni vid: pi0.5 za pick & place na Franki, stanje 27. 12. 2026
**Rok Merlak** - rok.merlak@student.um.si  
**Jaka Verk** - jaka.verk@student.um.si  

## Cilj

Model vid–jezik–akcija **pi0.5** (Physical Intelligence, učen na podatkih DROID) uporabiti brez dodatnega učenja (zero-shot) za preprosto nalogo pobiranja in odlaganja: **žogico položiti v lonček** z robotom Franka FR3. 

## Postavitev

| Del | Izbira |
|---|---|
| Model | `pi05_droid_jointpos` prek strežnika openpi (JAX), ukazi so ciljne lege sklepov s 15 Hz |
| Simulator | sim-evals (Isaac Lab, scena DROID: Franka + Robotiq 2F-85, zunanja kamera in kamera na zapestju) |
| Strojna oprema | RTX 5090 (32 GB), Ubuntu 24.04 |


## Kaj smo naredili

1. **Simulator smo prilagodili novejši programski opremi.** Obstoječi simulacijski projekt za DROID je bil narejen za starejšo različico simulatorja Isaac Sim, ki na našem računalniku z novo grafično kartico ne deluje. Prenesli smo ga na najnovejšo različico in pri tem uskladili vse dele, ki so se med različicama spremenili.
2. **Postavili smo delovno okolje.** Pripravili smo navodila in okolje, v katerem simulacija in model tečeta skupaj na isti grafični kartici. Odpravili smo več manjših težav z združljivostjo knjižnic in s pomanjkanjem pomnilnika.
3. **Odkrili smo, zakaj je robot sprva deloval slabo.** Nova različica simulatorja v načinu brez prikaza na zaslonu teksture nalaga postopoma, zato je model dobival zamegljene slike. Robot je takrat taval po mizi in prijemal v prazno. Ko smo to nastavitev izklopili, je nalogo opravil podobno kot v originalni objavi. Iz tega sklepamo, da je model **zelo občutljiv na kakovost slike**, kar bo pomembno tudi pri pravem robotu.
4. **Pripravili smo lastno nalogo "žogica v lonček".** Sceno smo izdelali na osnovi obstoječe DROID scene (žogica premera 5 cm, lonček premera 8 cm). Žogica in lonček sta ob vsakem poskusu na drugem, naključno izbranem mestu, vendar lahko isto zaporedje postavitev ponovimo, da so primerjave poštene.
5. **Vrednotenje poteka samodejno.** Simulacija sama ugotovi, ali je bila naloga uspešna (žogica je v lončku in robot jo je izpustil). Pri neuspehu zapiše, kje se je zataknilo: robot predmeta ni poskusil prijeti, ga je prijel, a ne dvignil, ali ga je dvignil, a ni odložil v posodo. Rezultati se shranijo v tabelo, za vsak poskus pa še slika trenutka prijema.

## Rezultati do zdaj

| Scena | Naloga | Epizod | Uspeh |
|---|---|---|---|
| 1 | kocka v skledo | 10 | _dopolni_ |


Opažanja: gibanje poteka v sunkih na ~0,5 s (model vrne kos 8 akcij, ki se izvede brez novega pogleda), kar je enako kot v originalu. Prijemalo se včasih dotakne mize, ker model globino oceni le približno.

## Naslednji koraki (faza 2, januar): "recept" za zero-shot


## Pričakovani rezultati

- **Izhodiščna uspešnost** pi0.5 brez učenja na nalogi žogica v lonček v simulaciji.
- **Tabela vplivov** posameznih nastavitev (uspešnost s 95 % intervalom zaupanja in vzroki neuspehov) ter priporočena postavitev. Cilj je **≥ 70 % v simulaciji**.
- Konec januarja prenos na pravo Franko z istim protokolom in **meritev razlike simulacija–resničnost**. Cilj je **≥ 50 % na robotu**.
- Če ostane čas, dodatno učenje z LoRA na lastnih demonstracijah.

Omejitev: pri 20 epizodah je interval zaupanja širok (±~20 pp), zato bomo kot zanesljive šteli le večje razlike, končne številke pa potrdili z več epizodami.
