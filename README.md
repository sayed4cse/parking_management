# Parking Management System Using Arduino Uno

[![CI](../../actions/workflows/ci.yml/badge.svg)](../../actions/workflows/ci.yml)

An Arduino UNO parking management controller (two IR sensors, servo-driven barrier gate, 16×2 I2C LCD that shows the free
slots), a host test bench that runs the firmware as compiled code without hardware, and the accompanying paper in IEEE
conference format.

**Author:** Md. Abu Sayed, Dept. of Computer Science and Engineering, European University of Bangladesh, Dhaka, Bangladesh.

## What is in this repository

```
.
├── firmware/
│   ├── parking_final/        final firmware (five-state machine; Listing 1 of the paper)
│   └── parking_baseline/     baseline (initial implementation; Algorithm 1 of the paper)
├── tests/                    host test bench: Arduino stubs, harness, experiments, fuzz test, timing, smoke test
├── results/                  experiments.json, fuzz.json, timing.json (reproducible with the Makefile)
├── figures/                  Figs. 1-12 of the paper (PNG/JPG), src/make_figures.py, photos/ (original photographs)
├── paper/                    Parking_Management_System_IEEE.docx and .pdf
├── docs/                     hardware.md, literature_matrix.xlsx, Review_Report_bn.docx (Bengali)
├── .github/workflows/ci.yml  CI: host test bench + compile for Arduino UNO (arduino-cli)
├── Makefile · requirements.txt · LICENSE · CITATION.cff
```

## Quick start

Requirements: `g++`, `make`, Python 3 with `pip install -r requirements.txt`.

```bash
make build        # compile both firmwares for the host test bench
make smoke        # fast sanity checks (seconds)
make experiments  # experiments E1-E6, about 2 minutes  -> results/experiments.json
make fuzz         # 1000 random pulse sets (E7)         -> results/fuzz.json
make timing       # code-derived timing                 -> results/timing.json, figures/fig12_*.png
make figures      # redraw the figures (Fig. 11 needs results/experiments.json)
```

To run the firmware on hardware, open `firmware/parking_final` in the Arduino IDE (see `firmware/README.md` for libraries,
pins and the wiring check).

## Main results (test bench, not hardware measurements)

| Experiment | Baseline | Final firmware |
|---|---|---|
| E1 nominal timing, 200 runs × 60 events | 200/200 runs correct | 200/200 runs correct |
| E2 second-sensor release time *r* | 0% wrong for *r* ≤ 1.9 s; 74–81% wrong for *r* ≥ 2.1 s | 0% wrong for all *r* (0.8–4.0 s) |
| E3 headway *h* between same-direction vehicles | 93–96% wrong for *h* ≤ 1.6 s; 68% at 1.8 s; 0% for *h* ≥ 2.0 s | 44% wrong at 0.8 s; 0% for *h* ≥ 1.2 s |
| E4 full lot (10 arrivals) | 5 admitted | 5 admitted |
| E5 vehicle reverses after the gate opens | blocked, gate open for the rest of the window | gate closed after the 10 s time-out |
| E6 long vehicle covering both sensors | 100/100 correct | 100/100 correct |
| E7 fuzz (1000 random pulse sets) | 437/1000 end blocked with the gate open | 0/1000 |
| Count stays within 0…N | yes | yes |

Code-derived timing of one gate cycle (virtual clock: loop 1 ms, LCD clear 20 ms, servo travel not modeled) is in `results/timing.json`
and Table VII of the paper. In the JSON files `v1` = baseline and `v2` = final firmware.

## Known limitations and open items

* The final firmware has **not** been run on the prototype; no hardware measurements were taken (evaluation plan in Section VI-D of the paper).
* The test bench uses ideal sensors and assumed timing ranges; it verifies control logic only.
* **Check the servo pin:** the sketches use D9, while the original report's diagrams appear to use D4 (see `firmware/README.md`).
* The baseline has four documented defects (D1–D4: no time-out, spurious re-trigger, lost closely following vehicles, early gate closing).
* The paper files are final documents; their build scripts are not part of this repository.

## Paper

`paper/Parking_Management_System_IEEE.pdf` (editable: `.docx`) — IEEE conference format, 7 pages, 12 figures, 9 tables, 10 references.
`docs/literature_matrix.xlsx` is the literature matrix of the 10 cited references.

## License and citation

Code: MIT (see `LICENSE`). The paper, figures and photographs are © Md. Abu Sayed unless stated otherwise; change the license
to suit your needs. Citation metadata is in `CITATION.cff`.

---

### বাংলা সারসংক্ষেপ

Arduino UNO-ভিত্তিক পার্কিং ম্যানেজমেন্ট কন্ট্রোলার (দুটি IR সেন্সর, servo গেট, I2C LCD), হার্ডওয়্যার ছাড়াই ফার্মওয়্যার চালানোর
টেস্ট বেঞ্চ, এবং IEEE ফরম্যাটের পেপার। `make smoke` দ্রুত পরীক্ষা চালায়; `make experiments` সব ফলাফল পুনরায় তৈরি করে।
ফলাফল সিমুলেশন-ভিত্তিক, হার্ডওয়্যারে মাপা নয়; servo-র পিন (D9 না D4) বাস্তব সার্কিটে যাচাই করুন।
