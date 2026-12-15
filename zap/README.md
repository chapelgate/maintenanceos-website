# ZAP baseline config for MaintenanceOS website

Use with estate `dell-services/dast/zap-run.sh` against `http://127.0.0.1:<port>/`:

```bash
WRK=<task>/out/raw/zap-baseline-wrk
mkdir -p "$WRK"
cp zap/baseline.conf "$WRK/baseline.conf"
/home/andy/chapelgate/dell-services/dast/zap-run.sh "$WRK" \
  "http://127.0.0.1:<port>/" zap-baseline.py \
  -c baseline.conf -J zap-baseline.json -r zap-baseline.html -I
```

Ignored rules and justifications live beside this file.
