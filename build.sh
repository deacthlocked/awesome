cat << 'EOF' > ~/scpi_psu_summary.sh
#!/usr/bin/env bash
set -euo pipefail

CSV_FILE="${1:-$HOME/psu_telemetry.csv}"

if [ ! -f "$CSV_FILE" ]; then
  echo "Error: CSV file $CSV_FILE not found." >&2
  exit 1
fi

awk -F',' '
NR == 1 { next }
{
  gsub(/^[[:space:]]+|[[:space:]]+$/, "", $2)
  gsub(/^[[:space:]]+|[[:space:]]+$/, "", $3)

  if ($2 ~ /^[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$/) {
    v = $2 + 0
    v_sum += v
    if (!v_init || v < v_min) v_min = v
    if (!v_init || v > v_max) v_max = v
    v_init = 1
    v_n++
  }

  if ($3 ~ /^[+-]?([0-9]+\.?[0-9]*|\.[0-9]+)([eE][+-]?[0-9]+)?$/) {
    a = $3 + 0
    a_sum += a
    if (!a_init || a < a_min) a_min = a
    if (!a_init || a > a_max) a_max = a
    a_init = 1
    a_n++
  }
}
END {
  printf "File: %s\n", FILENAME
  if (v_n > 0) {
    printf "Voltage (V) [n=%d]: min=%.4f avg=%.4f max=%.4f\n", v_n, v_min, v_sum / v_n, v_max
  } else {
    printf "Voltage (V) [n=0]: no valid numeric samples\n"
  }
  if (a_n > 0) {
    printf "Current (A) [n=%d]: min=%.4f avg=%.4f max=%.4f\n", a_n, a_min, a_sum / a_n, a_max
  } else {
    printf "Current (A) [n=0]: no valid numeric samples\n"
  }
}
' "$CSV_FILE"
EOF
chmod +x ~/scpi_psu_summary.sh
