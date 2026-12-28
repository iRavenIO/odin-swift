#!/bin/bash
# Runs a command that tests, and ends it when it stands still.
#
#   Scripts/test-watched.sh swift test --skip-build --no-parallel
#
# The output goes to test.log, not to a pipe: a failed expectation can print megabytes, and the test runner stands
# still when a pipe is full. `script` gives the command a terminal, so that the output is not held back in a buffer.
# When the command stands still for QUIET_SECONDS, or runs for LIMIT_SECONDS, the stacks of the test process go to
# stacks.txt, the command is ended and this script fails. Otherwise it ends as the command does.
#
# To stand still is: test.log does not grow, no process begins or ends, and all of them together use almost no
# processor time. A test that compiles for minutes without a word does not stand still, however slow the machine is.
#
# What comes into test.log and stacks.txt is printed as it comes, so that a machine that is lost in the middle still
# leaves a trace in the log of its job.
#
# No process that stays writes to the output of this script: whoever reads that output, as the runner of a step
# does, would wait for as long as such a process lives. What they say goes to files, and this script prints those.
set -u

quiet=${QUIET_SECONDS:-360}
limit=${LIMIT_SECONDS:-1500}
sample_limit=${SAMPLE_SECONDS:-30}
: > stacks.txt
: > test.log
: > sample.log

# Every process below the given one, parents before their children.
below() {
    local child
    for child in $(pgrep -P "$1"); do
        echo "$child"
        below "$child"
    done
}

# Changes when a process begins or ends below the command.
processes() { below "$runner" | sort | tr '\n' ' '; }

# The processor time of all processes below the command, in hundredths of a second. `ps` writes [[days-]hours:]minutes:seconds.
work() {
    ps -o time= -p "$(echo "$1" | tr ' ' ',')" 2>/dev/null | awk -F '[-:]' '
        { t = 0; for (i = 1; i <= NF; i++) t = t * (NF == 4 && i == 2 ? 24 : 60) + $i; sum += t }
        END { printf "%d", sum * 100 }'
}

# The processes on the terminal that `script` made. This finds those too whose parent is gone.
on_terminal() {
    local first tty
    first=$(pgrep -P "$runner" | head -n 1)
    [ -n "$first" ] || return 0
    tty=$(ps -o tty= -p "$first" | tr -d ' ')
    case $tty in ttys*) ps -t "$tty" -o pid= ;; esac
}

# Prints the lines that came into test.log since the last look. A failed expectation can be one line of megabytes.
printed=0
print_new() {
    local lines
    lines=$(wc -l < test.log 2>/dev/null) || return 0
    [ "$lines" -gt "$printed" ] || return 0
    sed -n "$((printed + 1)),$((lines))p" test.log | LC_ALL=C cut -c1-2000
    printed=$((lines))
}

# The stacks of one process. `sample` can wait for ever at a process that does not answer, so it has a limit too.
stacks() {
    local job end
    sample "$1" 5 -file /dev/stdout < /dev/null >> stacks.txt 2>> sample.log &
    job=$!
    end=$((SECONDS + sample_limit))
    while kill -0 "$job" 2>/dev/null; do
        if [ "$SECONDS" -ge "$end" ]; then
            # shellcheck disable=SC2046
            kill -KILL "$job" $(below "$job") 2>/dev/null
            echo "sample of process $1 did not return in $sample_limit seconds and was killed." | tee -a stacks.txt
            return
        fi
        sleep 1 > /dev/null 2>&1
    done
    wait "$job" || echo "sample of process $1 failed with code $?." | tee -a stacks.txt
}

stop() {
    echo "$1: the tests are ended."
    local all known tests pid left
    all=$(below "$runner")
    known=$( (echo "$all"; on_terminal) | sort -u)
    tests=$(for pid in $all; do
        ps -o command= -p "$pid" | grep -qE 'swiftpm-testing-helper|xctest' && echo "$pid"
    done)
    # No process with the name of a test runner: the deepest one then.
    [ -n "$tests" ] || tests=$(echo "$all" | tail -n 1)
    for pid in $tests; do
        echo "Stacks of process $pid: $(ps -o command= -p "$pid" | LC_ALL=C cut -c1-500)"
        stacks "$pid"
    done
    LC_ALL=C cut -c1-500 stacks.txt
    # shellcheck disable=SC2046,SC2086
    kill -KILL $all $(below "$runner") "$runner" 2>/dev/null
    sleep 2 > /dev/null 2>&1
    left=$(for pid in $known; do
        case $(ps -o stat= -p "$pid") in ("" | Z*) ;; (*) echo "$pid" ;; esac
    done)
    for pid in $left; do
        echo "Still running after the kill: $pid $(ps -o command= -p "$pid" | LC_ALL=C cut -c1-500)"
        kill -KILL "$pid" 2>/dev/null
    done
}

# The rest of the output, what the tools said, what failed, and how the output ends.
show() {
    print_new
    cat script.err sample.log
    echo "What failed, and the last lines:"
    grep -a "✘" test.log | LC_ALL=C cut -c1-2000
    tail -n "$1" test.log | LC_ALL=C cut -c1-2000
}

NO_COLOR=1 script -q -F test.log "$@" < /dev/null > /dev/null 2> script.err &
runner=$!

size=
tree=
used=0
since=$SECONDS
end=$((SECONDS + limit))
while kill -0 "$runner" 2>/dev/null; do
    print_new
    now=$(stat -f %z test.log 2>/dev/null)
    now_tree=$(processes)
    now_used=$(work "$now_tree")
    reason=
    # A whole second of work since the last sign of life, however long it took. A runner that only waits stays below.
    if [ "$now" != "$size" ] || [ "$now_tree" != "$tree" ] || [ $((now_used - used)) -ge 100 ]; then
        used=$now_used
        since=$SECONDS
    fi
    size=$now
    tree=$now_tree
    if [ $((SECONDS - since)) -ge "$quiet" ]; then
        reason="No output and no work for $quiet seconds"
    fi
    [ "$SECONDS" -lt "$end" ] || reason="The tests run for more than $limit seconds"
    if [ -n "$reason" ]; then
        stop "$reason"
        show 20
        exit 1
    fi
    sleep 5 > /dev/null 2>&1
done

wait "$runner"
status=$?
show 3
exit "$status"
