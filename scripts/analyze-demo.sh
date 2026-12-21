#!/usr/bin/env bash

mkdir -p reports
grep -E '^[0-9-]+ [0-9:]+ ERROR ' \
	logs/demo.log > reports/demo-errors.txt

