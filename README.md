# Beyond ATAR: Arabizi-to-Arabic transliteration

CSCE460402 Advanced Machine Learning, Fall 2026, The American University in Cairo.
Haya Shalaby and Joudy El Gayar. Instructor: Dr. Moustafa Youssef.

This repository extends the ATAR baseline ([Talafha, Abuammar and Al-Ayyoub, IJECE 11(3), 2021](http://ijece.iaescore.com/index.php/IJECE/article/view/22767)), a character-level LSTM encoder-decoder with global attention that transliterates Arabizi (Arabic written in Latin letters and digits, for example `7elo`) into Arabic script. We add attention variants (local-p, multi-width, local-m), a bidirectional encoder, early stopping, and a confusion-aware loss, and we evaluate every setting over several seeds with paired statistics.

## Requirements

Tested with Python 3.12.15 on Linux (WSL).

| Package | Version |
|---|---|
| tensorflow | 2.21.0 |
| tf_keras | 2.21.0 |
| keras | 3.15.1 |
| numpy | 2.5.4 |
| pandas | 3.0.6 |
| scipy | 1.18.1 |
| matplotlib | 3.11.2 |
| h5py | 3.14.0 |
| openpyxl | 3.1.5 |
| sacrebleu | 2.6.0 |
| arabic-reshaper | 3.1.0 |
| python-bidi | 0.6.12 |

Installation:

```
python -m venv atar
source atar/bin/activate
pip install tensorflow==2.21.0 tf_keras==2.21.0 keras==3.15.1 numpy pandas scipy matplotlib h5py openpyxl sacrebleu==2.6.0 arabic-reshaper==3.1.0 python-bidi==0.6.12
```

`seq2seq.py` sets `TF_USE_LEGACY_KERAS=1` itself, so no extra setting is needed. A GPU is optional: a single run takes minutes.

## Data

The Jordanian Arabizi-Arabic parallel corpus released with ATAR: https://github.com/bashartalafha/Arabizi-Transliteration

A copy is included here as `Arabizi-Arabic Parallel corpora.xlsx`. The code removes repeated inputs, which leaves 19,360 unique word pairs, and splits them 80/10/10 (1,936 test words).

## Model weights

Trained weights are saved as `weights.h5` inside each run folder under `logs/` (47 runs, about 154 MB in total). The demo needs only the folders it names below.

## Quick start: demo

```
bash demo_show.sh tamam kefak 7elo
```

`demo_show.sh` runs `demo.sh` and reorders and joins the Arabic letters so they display correctly in terminals without right-to-left support (it needs arabic-reshaper and python-bidi). `demo.sh` alone prints the same text in logical order. It loads the trained model for seed 57 (global attention, early stopping on validation accuracy) and prints the Arabic transliteration of each word. With no words it prompts for input.

Options:

```
bash demo.sh [--attn global|localp|multip|localm] [--seed 51..63] [--bi] [--conf 1.0] [--weights FOLDER] [word ...]
```

## Training a model

A run is configured with environment variables and takes the seed as its argument:

```
ES=Yes MONITOR=val_accuracy ATTN=localp SCORE=dot python seq2seq.py 51
```

| Variable | Values | Default |
|---|---|---|
| `ATTN` | `global`, `localp`, `multip`, `localm` | `global` |
| `SCORE` | `dot`, `general` | `dot` |
| `D` | attention window size | `3` |
| `BI` | `Yes`, `No` (bidirectional encoder) | `No` |
| `EPOCHS` | number of epochs | `30` |
| `ES` | `Yes`, `No` (early stopping, best weights restored) | `No` |
| `PATIENCE` | early-stopping patience | `5` |
| `MONITOR` | `val_loss`, `val_accuracy` | `val_loss` |
| `CONF` | weight of the confusion-aware loss, 0 turns it off | `0` |

Seeds used in the report: 51, 53, 55, 57, 59, 61, 63. Each run writes a folder `logs/Model_check_seed_<seed>_..._` containing `weights.h5`, `pred.txt`, `ref.txt` and `results.txt`. The folder name ends in `_es` or `_esacc` when early stopping was on (val_loss or val_accuracy) and `_conf<lambda>` when the confusion-aware loss was on. The queue scripts `run_*.sh` are the exact batches we ran.

## Reproducing the results

```
python final_table.py          # results table and paired tests -> final_results.csv
python conf_check.py           # emphatic-to-plain error rate (confusion-aware loss)
python loss_curves_final.py    # loss curves -> loss_curves_global.png, loss_curves_localp.png
python final_figures.py        # results_main.png, shapley_summary.png
python analyze_runs.py logs --sacrebleu       # CER, sacreBLEU, paired differences vs the baseline
python vote_compare.py logs                   # hard, weighted and stacked vote
python length_pred.py logs "Arabizi-Arabic Parallel corpora.xlsx"   # post-hoc length predictor
```

Explainability (attention heatmaps, occlusion, exact Shapley values):

```
bash shapley.sh --attn global --seed 51
```

## Repository layout

| Path | Content |
|---|---|
| `seq2seq.py` | Training and evaluation (all variants) |
| `seq2seq_viz.py` | Demo and explainability (attention, occlusion, Shapley) |
| `models/encoding.py` | Character encoding (sorted, so the letter-to-index map is identical in every process) |
| `demo.sh`, `demo_show.sh`, `shapley.sh` | Demo (plain and terminal-friendly) and explainability launchers |
| `run_*.sh` | Training queues used for the report |
| `final_table.py`, `analyze_runs.py`, `vote_compare.py`, `length_pred.py`, `conf_check.py` | Result tables and statistics |
| `logs/` | One folder per run |
| `keras-attention/` | Attention-layer code from the original ATAR repository |
| `out_final_*.txt`, `final_results.csv` | Final scores, vote and length-predictor outputs |

## Work division (technical)

Haya Shalaby: early stopping and loss curves, confusion-aware loss, explainability (heatmaps, occlusion, Shapley), encoding fix, final tables and statistics, demo.
Joudy El Gayar: bidirectional encoder runs, error analysis, CER and sacreBLEU scoring with paired statistics, vote comparison, post-hoc length predictor.

## Citation

```
Bashar Talafha, Analle Abuammar and Mahmoud Al-Ayyoub. ATAR: Attention-based LSTM for Arabizi transliteration.
International Journal of Electrical and Computer Engineering (IJECE), 11(3), 2327-2334, June 2021.
```

## AI use disclosure

Claude (Anthropic) was used as an assistant in this project. It helped write code, including this README and the demo display script (`demo_show.sh`), and it sped up the creation of the slides, the poster and the website, including their layout, wording and the checking of reported numbers against our result files. We thoroughly reviewed every piece of code and text it produced before using it, and we take responsibility for all of it. The experiments, results, statistics and conclusions are our own.
