set -euo pipefail

echo "Updating modules/miking"

if [ -d modules/miking/.git ]; then
  git -C modules/miking fetch --depth 1 origin HEAD
  git -C modules/miking reset --hard FETCH_HEAD
else
  git clone --depth 1 https://github.com/miking-lang/miking modules/miking
fi

echo "Bootstrapping mi compiler"

make -C modules/miking

echo "Building playground compiler"

MCORE_LIBS=stdlib=$(pwd)/modules/miking/src/stdlib ./modules/miking/build/mi compile ./src/playground/compiler.mc --to-es --output ./src/playground/compiler.mjs
sed -i "s|$(pwd)|.|g" ./src/playground/compiler.mjs

echo "Testing playground compiler"

ROOT=$(pwd)
TEST_DIR=$(mktemp -d)
trap 'rm -rf "$TEST_DIR"' EXIT

for file in ./modules/miking/src/test/playground/*.mc; do
  grep -q -e "-- title: " "$file" || continue
  cp "$file" "$TEST_DIR/playground.mc"
  (cd "$TEST_DIR" && MCORE_LIBS=stdlib=$ROOT/modules/miking/src/stdlib node "$ROOT/modules/miking/misc/node/node-run.mjs" "$ROOT/src/playground/compiler.mjs" > /dev/null)
done
