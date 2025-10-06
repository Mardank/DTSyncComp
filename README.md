# Compression Stackelberg

A MATLAB implementation of compression-based Stackelberg game optimization for wireless communication systems.

## Overview

This project implements a Stackelberg game framework for optimizing compression and transmission strategies in multi-user wireless communication systems. The system considers compression ratios, bandwidth allocation, and processing frequencies to minimize total transmission time while maintaining distortion constraints.

## Project Structure

`
compression-stackelberg/
├── src/
│   ├── simulations/          # Main simulation scripts
│   ├── tests/               # Test scripts and validation
│   └── examples/            # Example usage and plotting
├── functions/               # Core algorithm implementations
│   ├── algorithm/          # Optimization algorithms
│   ├── calc_function/      # Calculation functions
│   ├── plotting/           # Plotting utilities
│   ├── monte_carlo/        # Monte Carlo simulation functions
│   └── simulation_parameter/ # Parameter configuration
├── results/                # Simulation results and plots
├── data/                   # Data files
│   ├── raw/               # Raw data files
│   └── processed/         # Processed data files
├── docs/                   # Documentation
└── _old_data/             # Legacy data (archived)
`

## Key Features

- **Stackelberg Game Optimization**: Implements leader-follower optimization for compression and transmission strategies
- **Multiple Baseline Modes**: Supports centralized, baseline, and worst-case optimization approaches
- **Monte Carlo Evaluation**: Statistical analysis of algorithm performance
- **Comprehensive Plotting**: Visualization tools for results analysis
- **Modular Design**: Well-organized function structure for easy extension

## Main Components

### Core Algorithms
- stackelberg_algorithm.m: Main Stackelberg optimization algorithm
- mc_evaluation.m: Monte Carlo evaluation framework
- centralized_problem_minmax.m: Centralized optimization baseline

### Simulation Scripts
- un_globecom_simulation.m: Main simulation runner
- Various parameter variation studies in src/simulations/

### Test Suite
- Comprehensive test scripts in src/tests/
- Validation of different scenarios and edge cases

## Usage

### Running Simulations

1. **Main Simulation**:
   `matlab
   run('src/simulations/run_globecom_simulation.m')
   `

2. **Parameter Studies**:
   `matlab
   run('src/simulations/vary_parameters/run_varcomplexity.m')
   `

### Testing

Run the test suite:
`matlab
run('src/tests/start_compare_schemes.m')
`

## Dependencies

- MATLAB R2019b or later
- CVX optimization toolbox
- MOSEK solver (recommended)

## Configuration

Simulation parameters are configured in the unctions/simulation_parameter/ directory. Key parameters include:

- Number of users (K)
- Maximum iterations (L_max)
- Convergence tolerance
- Channel parameters
- Compression constraints

## Results

Simulation results are stored in the esults/ directory, organized by:
- Parameter variation studies
- Convergence analysis
- Scenario comparisons
- Publication-ready plots

## Documentation

Additional documentation can be found in the docs/ directory.

## License

This project is part of research conducted at TU Darmstadt, Germany.

## Contact

For questions or issues, please contact the development team.
