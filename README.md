# AES-128 VHDL Simulation Setup on macOS

This guide explains how to compile and simulate the AES-128 VHDL project
with **GHDL** and inspect waveforms with **GTKWave** on macOS.

## 1. Install Homebrew

If Homebrew is not already installed, follow the instructions on the
official website:

<https://brew.sh/>

Check that it is available:

``` bash
brew --version
```

## 2. Install GTK+ 3 dependencies

GTKWave needs GTK libraries. Install GTK+ 3 with Homebrew:

``` bash
brew install gtk+3
```

If GTKWave reports that `gtk-mac-integration` is missing, install it if
the formula is available:

``` bash
brew install gtk-mac-integration
```

## 3. Install GHDL

Install a GHDL build compatible with your Mac's processor architecture
and macOS version.

Make sure the GHDL `bin` directory is included in your `PATH`. If you
installed GHDL in a custom location, add its `bin` directory to your
shell configuration. For zsh, edit `~/.zshrc` and add a line in this
format:

``` bash
export PATH="/path/to/ghdl/bin:$PATH"
```

Replace `/path/to/ghdl/bin` with the actual location of your GHDL `bin`
directory.

Reload the shell configuration:

``` bash
source ~/.zshrc
```

Verify the installation:

``` bash
ghdl --version
```

## 4. Install GTKWave

Install a GTKWave build compatible with your macOS version. Open GTKWave
once to confirm that it launches.

You can also test it from Terminal:

``` bash
gtkwave
```

If the command is not found, make sure the GTKWave executable is
available through your `PATH`.

## 5. Check the project structure

The project should contain the VHDL source files and the GHDL script.
The script creates the library folders as needed.

``` text
Chifrement-AES-128bits/
├── SRC/
│   ├── THIRDPARTY/
│   │   └── CryptPack.vhd
│   ├── RTL/
│   │   └── AES design files
│   └── BENCH/
│       └── Testbench files
├── LIB/
│   ├── LIB_AES/
│   ├── LIB_RTL/
│   └── LIB_BENCH/
├── cprojet_ghdl.sh
└── aes_simulation.ghw
```

The three libraries are: - `LIB_AES`: shared package(s), including
`CryptPack.vhd` - `LIB_RTL`: AES hardware design - `LIB_BENCH`:
testbenches and their configurations

## 6. Run the AES simulation

Open Terminal and change to the root directory of the cloned project:

``` bash
cd /path/to/Chifrement-AES-128bits
```

Replace `/path/to/Chifrement-AES-128bits` with the directory where you
cloned the repository.

Make the script executable (only needed once):

``` bash
chmod +x cprojet_ghdl.sh
```

Run it:

``` bash
./cprojet_ghdl.sh
```

The script performs the following steps:

1.  Creates and prepares the GHDL library directories.
2.  Analyzes the shared package.
3.  Analyzes the RTL design files.
4.  Analyzes the RTL configurations.
5.  Analyzes the testbench files.
6.  Analyzes the testbench configurations.
7.  Elaborates `AES_tb_conf`.
8.  Runs the simulation with a configured stop time of `100 us`.
9.  Writes the waveform to `aes_simulation.ghw`.

## 7. Open the waveform manually

If the simulation has already generated the waveform, open it again
with:

``` bash
gtkwave aes_simulation.ghw
```

In GTKWave, add the signals you want to inspect to the waveform display.

## 8. Check the AES-128 test vector

A commonly used AES-128 known-answer test vector is:

  Parameter             Hexadecimal value
  --------------------- ------------------------------------
  Plaintext             `00112233445566778899AABBCCDDEEFF`
  Key                   `000102030405060708090A0B0C0D0E0F`
  Expected ciphertext   `69C4E0D86A7B0430D8CDB78070B4C55A`

The plaintext is 16 bytes (128 bits), matching the AES block size.
Compare the ciphertext produced by the VHDL design with the expected
ciphertext above.
