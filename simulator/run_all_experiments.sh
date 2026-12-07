#!/usr/bin/env bash

rm -rf results/*

echo "Running experiment 1: Comparing branch prediction accuracy, misprediction rate, MPKI, and IPC across all predictors"
./run_compare_predictors.sh

echo "Running experiment 2: Evaluating predictor performance under comparable hardware storage budgets"
./run_comparable_storage.sh

echo "Running experiment 3: Analyzing the impact of global history length on perceptron-based predictors"
./run_history_length.sh

echo "Running experiment 4: Investigating hardware storage versus prediction accuracy trade-offs"
./run_storage_budget.sh
