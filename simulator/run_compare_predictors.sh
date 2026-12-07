
#!/bin/bash


cd "$(dirname "$0")" || exit 1

SIM="$PWD/ss3/sim-outorder"

FASTFWD=1000000
MAXINST=1000000

BENCHMARKS="gcc li perl go ijpeg"

PREDICTORS="taken nottaken bimod 2lev comb perfect gshare bimode perceptron hybrid"

mkdir -p results
mkdir -p results/exp_compare_predictors

for BENCH in $BENCHMARKS
do
    for PRED in $PREDICTORS
    do
        EXTRA=""

        case "$PRED" in
            gshare)
                EXTRA="-research:kb 4 -research:gh 8"
                ;;
            bimode)
                EXTRA="-research:kb 4 -research:gh 11"
                ;;
            perceptron)
                EXTRA="-research:kb 4 -research:h 28"
                ;;
            hybrid)
                EXTRA="-research:kb 4 -research:h 28 -research:gh 8 -research:chooser 8192"
                ;;
        esac

        NAME="${BENCH}_${PRED}"

        echo "Running $BENCH with $PRED"

        ./Run.pl \
            -db ./bench.db \
            -dir "results/exp_compare_predictors/$NAME" \
            -benchmark "$BENCH" \
            -sim "$SIM" \
            -args "-fastfwd $FASTFWD -max:inst $MAXINST -bpred $PRED $EXTRA" \
            > "results/exp_compare_predictors/$NAME.out" 2>&1

        if [ $? -eq 0 ]; then
            echo "Run.pl finished: $NAME (check log)"
        else
            echo "Failed: $NAME"
        fi
    done
done

echo "All simulation attempts finished."

