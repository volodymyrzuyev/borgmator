function finishUp() {
    local fail=$1
    local stderr=$2
    local stdout=$3


    jq -n \
        --arg fail "$fail" \
        --arg err "$stderr" \
        --arg out "$stdout" \
        '{
          "fail": $fail,
          "err": ($err | fromjson? // $err),
          "out": ($out | fromjson? // $out),
        }' > "$logPath/$archiveName.json"
}

source $1
archiveName="$serviceName-$(date +%Y-%m-%d-%H-%M-%S)"
export BORG_EXIT_CODES='modern'
export BORG_RSH='ssh -o BatchMode=yes'
export BORG_REPO="ssh://$borgUser@$borgServerDomain$borgRemotePath"

export logPath="/logs/borg/$(date +%Y-%m-%d)"
mkdir -p "$logPath"

ping -q -c 1 "$borgServerDomain" > /dev/null
if [ $? -ne 0 ]; then
    finishUp "Borg server: $borgServerDomain not up" "" ""
    exit 1
fi
temp=$(mktemp)
createStdOut=$(borg create --json --log-json ::$archiveName $whatToBackUp 2> "$temp")
createStdErr=$(<"$temp")
rm "$temp"

finishUp "" "$createStdErr" "$createStdOut"
