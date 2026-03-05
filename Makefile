-include .env

.PHONY: help build test clean deploy deploy-anvil deploy-sepolia help

help:
	@echo "Available commands:"
	@echo "  make build              - Build the project"
	@echo "  make test               - Run all tests"
	@echo "  make test-v             - Run tests with verbose output"
	@echo "  make clean              - Clean build artifacts"
	@echo "  make deploy-anvil       - Deploy to local Anvil chain"
	@echo "  make deploy-sepolia     - Deploy to Sepolia testnet"
	@echo "  make anvil              - Start local Anvil node"
	@echo "  make format             - Format Solidity code"
	@echo "  make lint               - Lint Solidity code"

build:
	forge build

test:
	forge test

test-v:
	forge test -vvv

test-gas:
	forge test --gas-report

clean:
	forge clean

deploy-anvil:
	@echo "Make sure Anvil is running (anvil command in another terminal)"
	forge script script/DeployFundMe.s.sol --fork-url http://localhost:8545 --broadcast

deploy-sepolia:
	@echo "Deploying to Sepolia testnet..."
	forge script script/DeployFundMe.s.sol --rpc-url $(SEPOLIA_RPC_URL) --private-key $(PRIVATE_KEY) --broadcast --verify

anvil:
	anvil

format:
	forge fmt

lint:
	solc --lint src/*.sol script/*.sol

all: build test

.DEFAULT_GOAL := help
