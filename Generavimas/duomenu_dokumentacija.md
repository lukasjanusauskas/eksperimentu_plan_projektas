### Stulpelių dokumentacija

- article\_id – straipsnio ID (eksperimentinis blokas)
- article\_group – tipas: locus (turi fizinę vietą), mentioned\_only (tik paminėta, \[]) arba empty (be vietų, \[])
- n\_gold\_loci – tikrųjų vietovių skaičius (0, 1, 2, ...)
- condition\_id – sąlygos kodas (C01–C32)
- model\_tag – tikslus modelio ir kvantizacijos pavadinimas
- global\_run\_order – atsitiktinė vykdymo eilė bloko viduje
- prompt\_language – užklausos kalba (LT / EN)
- few\_shot – pavyzdžių skaičius (0 / 3)
- role\_header – rolės antraštė pradžioje (No / Yes)
- quantization – modelio kvantizavimas (Q4\_K\_M / Q8\_0)
- thinking – įjungtas mąstymas (OFF / ON)
- json\_valid – 1 jei tinkamas JSON formatas, 0 jei ne
- truncated – 1 jei atsakymas nutrūko dėl žetonų limito, 0 jei ne
- error\_flag – 1 jei API/tinklo klaida, 0 jei ok
- n\_pred\_loci – modelio ištrauktų vietovių skaičius (-1, jei json\_valid = 0)
- exact\_match – 1 jei visas vietovių rinkinys 100 % sutapo su rankiniu žymėjimu, kitaip 0
- locus\_f1 (2 \* TP\_obj / (n\_pred\_loci + n\_gold\_loci)) – F1 balas objektų lygiu (skaičiuoja tik visiškai sutapusius objektus). Objektas užskaitomas tik tada, jei visi jo laukai (settlement, street, poi ir t. t.) sutampa 100 %
- field\_precision (TP\_field / n\_pred\_fields) – kiek iš modelio grąžintų (raktas, reikšmė) porų buvo teisingos
- field\_recall (TP\_field / n\_gold\_fields) – kokią dalį rankinių žymėjimų (raktas, reikšmė) porų modelis rado
- field\_f1 (2 \* field\_precision \* field\_recall / (field\_precision + field\_recall)) – F1 balas iš field\_precision ir field\_recall. Kiekvieno objekto viduje skaičiuoja atskirai kiekvieną (settlement, street, poi ir t. t.).
- latency\_ms – užklausos trukmė milisekundėmis
- prompt\_tokens – užklausos token skaičius
- output\_tokens – output token  skaičius
- thinking\_chars – <think> teksto ilgis simboliais (0, kai OFF)

### Pavyzdys metrikų skaičiavimo:

Tikras atsakymas: \[{"settlement": "Marijampolė", "street": "Užtvankos g."}]

Spėjimas: \[{"settlement": "Marijampolė"}]



Gaunami įverčiai:

```
exact\_match = 0

locus\_f1 = 0

field\_f1 = 0.6667
```
