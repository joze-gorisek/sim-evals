# Strojni vid: pi0.5 za pick & place na Franki, stanje 28. 12. 2026
**Rok Merlak** - rok.merlak@student.um.si  
**Jaka Verk** - jaka.verk@student.um.si  

## Cilj

Model vid–jezik–akcija **pi0.5** (Physical Intelligence, učen na podatkih DROID) uporabiti brez dodatnega učenja (zero-shot) za preprosto nalogo pobiranja in odlaganja: **žogico položiti v posodo** z robotom Franka FR3.

## Postavitev

| Del | Izbira |
|---|---|
| Model | `pi05_droid_jointpos` prek strežnika openpi (JAX), ukazi so ciljne lege sklepov s 15 Hz |
| Simulator | sim-evals (Isaac Lab, scena DROID: Franka + Robotiq 2F-85, zunanja kamera in kamera na zapestju) |
| Strojna oprema | RTX 5090 (32 GB), Ubuntu 24.04 |


Opažanja: gibanje poteka v sunkih na ~0,5 s (model vrne kos 8 akcij, ki se izvede brez novega pogleda), kar je enako kot v originalu. Prijemalo se včasih dotakne mize, ker model globino oceni le približno.

## One shot žogica v lonček

Vsako nastavitev smo preizkusili s 40 epizodami (seme 0 in 1, po 20 epizod), ključne pa s 100 epizodami (semena 0–4). Naenkrat smo spremenili le eno nastavitev. Interval je 95 % interval zaupanja (Wilson).

### Korak 1: izhodišče

Oranžna žogica Ø 5 cm, lonček Ø 8 cm, ukaz "put the ball in the cup": **13/40 (33 %, 21–47 %)**. Robot je žogico vedno poskusil prijeti, neuspehi pa so bili razdeljeni med zgrešene prijeme in zgrešena odlaganja.

### Korak 2: besedilo ukaza

| Ukaz | Uspeh | 95 % interval |
|---|---|---|
| "put the ball in the cup" | 13/40 (33 %) | 21–47 % |
| "put the orange ball in the blue cup" | 15/40 (38 %) | 25–52 % |
| "find the ball on the table, grip it and drop it into the cup" (le seme 0) | 8/20 (40 %) | 22–61 % |
| "move the ball from the table into the cup" (le seme 0) | 7/20 (35 %) | 18–57 % |
| teniška žogica + skleda: "put the tennis ball in the bowl" | 42/100 (42 %) | 33–52 % |
| teniška žogica + skleda: "put the yellow tennis ball in the blue bowl" | 45/100 (45 %) | 36–55 % |

**Formulacija ukaza nima vpliva.** Model nalogo razume pri vseh formulacijah. Razlike med semeni so bile večje kot razlike med ukazi. Z enim semenom smo videli navidezno izboljšanje (10/20 z barvami), ki se z drugim semenom ni ponovilo.  
Pri ukazih pazimo na to kakšne besede se v DROID bazi pojavljajo. Npr. grip se v DROID pojavi natanko 1x a je še vedno uspešno pobiral 40% časa. Največkrat je uporabljeno move in put.

### Korak 3: horizont izvajanja (koliko akcij robot izvede pred novim pogledom)

| Horizont | Uspeh | 95 % interval | Prijel, ni dvignil |
|---|---|---|---|
| 4 (~0,27 s) | 11/40 (28 %) | 16–43 % | 17 |
| 6 (~0,4 s) | 15/40 (38 %) | 24–53 % | 9 |
| 8 (~0,53 s, privzeto) | **19/40 (48 %)** | 33–63 % | 9 |

**Krajši horizont ne pomaga.** Pri horizontu 4 se je število zgrešenih prijemov podvojilo, ker model med približevanjem pogosteje "premisli". Ostanemo pri 8, s katerim je bil model tudi učen.

### Korak 4: predmeti

| Žogica / posoda | Uspeh | Dvignil, ni odložil | Prijel, ni dvignil |
|---|---|---|---|
| oranžna Ø 5 cm / lonček Ø 8 cm | 19/40 (48 %) | 12 | 9 |
| teniška Ø 6,7 cm / skodelica Ø 8 cm | 15/40 (38 %) | 22 | 3 |
| teniška Ø 6,7 cm / skleda Ø 12 cm | 42/100 (42 %) | 52 | 6 |

**Teniška žogica skoraj reši prijemanje** (zgrešenih prijemov 3–6 %). Odlaganje pa je ostalo glavna težava, tudi pri širši posodi. Težava torej ni v natančnosti ciljanja. Pregled posnetkov je pokazal, da robot žogico prime, jo začne dvigovati in jo nato **izpusti, še preden se premakne proti posodi**.

### Korak 5: lega zunanje kamere

| Premik kamere | Uspeh (semeni 0, 1) |
|---|---|
| privzeta lega | 17/40 (43 %) |
| 5 cm levo | 18/40 (45 %) |
| 5 cm desno | 16/40 (40 %) |
| 5 cm višje | 18/40 (45 %) |

**Premik kamere za ±5 cm nima vpliva.** Na pravem robotu kamere ni treba postaviti na centimeter natančno.

### Korak 6: prezgodnje odpiranje prijemala

Zapisali smo surovi ukaz modela za prijemalo v vsakem koraku. Med držanjem teniške žogice ukaz niha okoli 0,5–0,6, ker je prijemalo na žogici zaprto le ~15 % in model ni prepričan, da jo drži. Original ukaz binarizira pri 0,5, zato že majhen padec odpre prijemalo. Od 10 prezgodnjih odprtij jih je imelo 8 ukaz med 0,25 in 0,49, namerni spusti nad posodo pa imajo ukaz pod 0,13.

Zato smo dodali **histerezo**: prijemalo se zapre pri ukazu nad 0,5, odpre pa šele pod izbranim pragom.

| Prag za odpiranje | Uspeh | 95 % interval | Dvignil, ni odložil | Prijel, ni dvignil |
|---|---|---|---|---|
| 0,5 (brez histereze) | 42/100 (42 %) | 33–52 % | 52 | 6 |
| 0,3 | 16/40 (40 %) | 26–55 % | 23 | 1 |
| **0,1** | **32/40 (80 %)** | **65–90 %** | 8 | 0 |

**Histereza s pragom 0,1 podvoji uspešnost.** To je edina razlika v fazi 2, kjer se intervala zaupanja ne prekrivata, zato je statistično zanesljiva. Prag 0,3 ne zadošča, ker večina prezgodnjih odprtij pade pod 0,3.

### Recept (stanje 28. 12.)

| Nastavitev | Vrednost |
|---|---|
| Horizont izvajanja | 8 akcij (~0,5 s) |
| Ukaz | preprost, npr. "put the tennis ball in the bowl" |
| Žogica | teniška (Ø 6,7 cm) |
| Posoda | ni kritična (Ø 8–12 cm) |
| Zunanja kamera | približno kot v DROID, ±5 cm ni pomembno |
| Prijemalo | histereza: zapri nad 0,5, odpri pod 0,1 |
| **Uspešnost v simulaciji** | **80 % (65–90 %), 40 epizod** |

Vse nastavitve so na strani odjemalca ali v izbiri predmetov, zato jih lahko brez sprememb prenesemo na pravega robota.

## Naslednji koraki

1. **Potrditev recepta s 100 epizodami** (semena 0–4).
2. **Signal položaja prijemala**: preveriti, ali na negotovost modela vpliva šum, ki ga simulator doda na položaj prijemala.
3. **franky-sim** (MuJoCo, FR3): preizkus krmilne verige strežnik → odjemalec pri 15 Hz → franky → robot (gladkost gibov, zakasnitve, omejitve, prijemalo s histerezo) pred priklopom na pravi robot.
4. **Prenos na pravi FR3** z istim protokolom in meritev razlike simulacija–resničnost. Odprto vprašanje: DROID je učen s prijemalom Robotiq 2F-85. Če bomo uporabljali Franka Hand, bo model v zapestni kameri videl drugačno prijemalo.

## Pričakovani rezultati

- **≥ 70 % v simulaciji**: doseženo (80 %), potrditev s 100 epizodami sledi.
- Konec januarja prenos na pravo Franko z istim protokolom in **meritev razlike simulacija–resničnost**. Cilj je **≥ 50 % na robotu**.
- Če ostane čas, dodatno učenje z LoRA na lastnih demonstracijah.

Omejitev: pri 40 epizodah je interval zaupanja še vedno širok (±~15 pp), zato kot zanesljive štejemo le razlike, pri katerih se intervala ne prekrivata. Med zagoni z istim semenom se lege predmetov ne ponovijo povsem natančno, ker generator naključnih števil porabi tudi simulator.
