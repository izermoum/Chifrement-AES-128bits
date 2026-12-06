
#!/bin/bash
set -e

PROJECTNAME="$(cd "$(dirname "$0")" && pwd)"

BUILD_DIR="$PROJECTNAME/build"

LIB_AES="$BUILD_DIR/LIB_AES"
LIB_RTL="$BUILD_DIR/LIB_RTL"
LIB_BENCH="$BUILD_DIR/LIB_BENCH"

STD="08"

echo "=================================="
echo " AES-128 GHDL compilation"
echo "=================================="

# Create clean GHDL libraries
echo "Creating libraries..."

mkdir -p "$LIB_AES" "$LIB_RTL" "$LIB_BENCH"

rm -f "$LIB_AES"/*.cf
rm -f "$LIB_RTL"/*.cf
rm -f "$LIB_BENCH"/*.cf

# Compile third-party package
echo "Compiling CryptPack..."

ghdl -a --std=$STD \
  --work=LIB_AES \
  --workdir="$LIB_AES" \
  "$PROJECTNAME/SRC/THIRDPARTY/CryptPack.vhd"

# Compile RTL entities
echo "Compiling RTL entities..."

RTL_FILES=(
  SBox.vhd
  SubBytes.vhd
  AddRoundKey.vhd
  ShiftRows.vhd
  ProduitMatrix.vhd
  MixColums.vhd
  AESRound.vhd
  KeyExpander.vhd
  KeyExpander_FSM_Moor.vhd
  KeyExpansion_I_O.vhd
  Counter.vhd
  FSM_AES.vhd
  AES.vhd
)

for FILE in "${RTL_FILES[@]}"; do
  echo "  -> $FILE"

  ghdl -a --std=$STD \
    --work=LIB_RTL \
    --workdir="$LIB_RTL" \
    -P"$LIB_AES" \
    "$PROJECTNAME/SRC/RTL/$FILE"
done

# Compile RTL configurations
echo "Compiling RTL configurations..."

RTL_CONFIGS=(
  SubBytes_conf.vhd
  MixColums_conf.vhd
  AESRound_conf.vhd
  KeyExpansion_I_O_conf.vhd
  AES_conf.vhd
)

for FILE in "${RTL_CONFIGS[@]}"; do
  echo "  -> $FILE"

  ghdl -a --std=$STD \
    --work=LIB_RTL \
    --workdir="$LIB_RTL" \
    -P"$LIB_AES" \
    "$PROJECTNAME/SRC/RTL/$FILE"
done

# Compile testbench entities
echo "Compiling testbenches..."

BENCH_FILES=(
  SBox_tb.vhd
  SubBytes_tb.vhd
  AddRoundKey_tb.vhd
  ShiftRows_tb.vhd
  MixColums_tb.vhd
  AESRound_tb.vhd
  KeyExpander_tb.vhd
  KeyExpansion_I_O_tb.vhd
  AES_tb.vhd
)

for FILE in "${BENCH_FILES[@]}"; do
  echo "  -> $FILE"

  ghdl -a --std=$STD \
    --work=LIB_BENCH \
    --workdir="$LIB_BENCH" \
    -P"$LIB_AES" \
    -P"$LIB_RTL" \
    "$PROJECTNAME/SRC/BENCH/$FILE"
done

# Compile testbench configurations
echo "Compiling testbench configurations..."

BENCH_CONFIGS=(
  SubBytes_tb_conf.vhd
  MixColums_tb_conf.vhd
  AESRound_tb_conf.vhd
  keyExpansion_I_O_tb_conf.vhd
  AES_tb_conf.vhd
)

for FILE in "${BENCH_CONFIGS[@]}"; do
  echo "  -> $FILE"

  ghdl -a --std=$STD \
    --work=LIB_BENCH \
    --workdir="$LIB_BENCH" \
    -P"$LIB_AES" \
    -P"$LIB_RTL" \
    "$PROJECTNAME/SRC/BENCH/$FILE"
done

echo "=================================="
echo " Compilation completed!"
echo "=================================="

echo "Running AES testbench..."

cd "$PROJECTNAME"

echo "Elaborating AES testbench..."

ghdl -e --std=$STD \
  --work=LIB_BENCH \
  --workdir="$LIB_BENCH" \
  -P"$LIB_AES" \
  -P"$LIB_RTL" \
  AES_tb_conf

echo "Starting simulation..."

ghdl -r --std=$STD \
  --work=LIB_BENCH \
  --workdir="$LIB_BENCH" \
  -P"$LIB_AES" \
  -P"$LIB_RTL" \
  AES_tb_conf \
  --stop-time=100us \
  --wave=aes_simulation.ghw

