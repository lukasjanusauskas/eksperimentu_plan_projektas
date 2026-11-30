# Modelio atrinkimas

| Modelis | Užklausos | Teisingas JSON | Nutrūkę | Vid. `field_f1` | Geriausia kombinacija | Vid. trukmė | Sprendimas |
|---|---:|---:|---:|---:|---:|---:|---|
| **Qwen3-4B** | 640 | 99.7 % | 2 (0.3 %) | **0.518** | **0.585** | 18.2 s | **Pasirinktas** |
| Gemma4-E2B | 640 | 98.8 % | 0 (0.0 %) | 0.440 | 0.495 | 6.2 s | Atmestas |
| Qwen3.5-4B | 285* | 64.6 % | 101 (35.4 %) | 0.388 | 0.535 | 51.2 s | Atmestas (`think=ON` užstrigimai, vis kartoja tą patį) |

*\*Sustabdyta anksčiau, nes vis užstrigdavo*
