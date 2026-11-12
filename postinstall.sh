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
