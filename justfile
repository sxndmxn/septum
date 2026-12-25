default:
    @just --list

# Build ./septum.
build:
    blood build septum.main -o septum

# Check the types and the style, keep the parts of septum apart, and run all tests.
check: build
    blood check
    blood lint
    ./septum check
    blood test

# Install for this user.
install: build
    install -Dm755 septum ~/.local/bin/septum
