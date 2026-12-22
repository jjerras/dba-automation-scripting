#!/usr/bin/env bash

logfile="${1:-logs/database.log}"
reports_dir="reports/00_log-analyzer"

basename=$(basename "$logfile" .log)
timestamp=$(date '+%Y-%m-%d_%H-%M-%S')
report_file="$reports_dir/errors_${basename}_${timestamp}.txt"

if [[ ! -f "$logfile" || ! -r "$logfile" ]]; then
	echo "FEL: Loggfilen '$logfile' saknas eller saknar läsrättigheter." >&2
	exit 1
fi

mkdir -p "$reports_dir"

error_lines=$(grep -E '^[0-9-]+ [0-9:]+ ERROR ' "$logfile")

if [[ -z "$error_lines" ]]; then
	error_count=0
else
	error_count=$(echo "$error_lines" | wc -l)
fi

{
	echo "=========================================="
	echo "FELRAPPORT FÖR: $logfile"
	echo "Genererad:      $(date '+%Y-%m-%d %H:%M:%S')"
	echo "Totalt antal:   $error_count st"
	echo "=========================================="
	echo ""
	if [[ "$error_count" -gt 0 ]]; then
		echo "$error_lines"
	else
		echo "Inga fel hittades i loggen."
	fi
} > "$report_file"

echo "Analys klar för: $logfile"
echo "Antal hittade fel: $error_count"
echo "Rapport skapad: $report_file"
echo "Rapport sparad i: $reports_dir"

max_reports=30

# Hittar alla errors_*.txt, sorterar nyast först (ls -t) och väljer ut rad 31 och framåt (tail -n +31)
old_reports=$(ls -1t "$reports_dir"/errors_*.txt 2>/dev/null | tail -n +$((max_reports + 1)))

if [[ -n "$old_reports" ]]; then
	echo "$old_reports" | xargs rm -f
	echo "Rensade gamla rapporter (max $max_reports sparade)."
fi