# Compression Stackelberg - Project Documentation

## Project Overview

This MATLAB project implements a compression-based Stackelberg game optimization framework for wireless communication systems. The system optimizes compression ratios, bandwidth allocation, and processing frequencies to minimize total transmission time while maintaining distortion constraints.

## Architecture

### Core Components

1. **Stackelberg Algorithm** (unctions/stackelberg_algorithm.m)
   - Main optimization algorithm implementing leader-follower game theory
   - Supports multiple baseline modes (centralized, baseline, worst-case)
   - Iterative optimization with convergence checking

2. **Monte Carlo Evaluation** (unctions/mc_evaluation.m)
   - Statistical analysis framework
   - Performance evaluation across multiple random scenarios
   - Convergence analysis and result aggregation

3. **Optimization Problems**
   - centralized_problem_minmax.m: Centralized optimization baseline
   - leader_opt_problem_minmax_base.m: Leader optimization
   - Various follower optimization functions

### Directory Structure

`
src/
├── simulations/          # Main simulation scripts
│   ├── run_globecom_simulation.m    # Main simulation runner
│   ├── run_calc_gain.mlx            # Gain calculation
│   ├── run_calc_deviation.mlx       # Deviation analysis
│   ├── vary_parameters/             # Parameter variation studies
│   ├── convergence/                 # Convergence analysis
│   └── scenario_barplot/            # Scenario visualization
├── tests/               # Test scripts and validation
│   ├── start_compare_schemes.m      # Scheme comparison tests
│   ├── test_*.m                     # Individual test scripts
│   └── calc_expected_channel_power.mlx
└── examples/            # Example usage and plotting
    └── (plotting utilities and examples)

functions/               # Core algorithm implementations
├── algorithm/          # Optimization algorithms
│   ├── min_max/        # Min-max optimization problems
│   └── update_lambda_all_followers.m
├── calc_function/      # Calculation functions
│   ├── help_function/  # Helper functions
│   ├── system_model/   # System modeling functions
│   ├── lagrange_dual/  # Lagrange dual functions
│   └── follower_functions/ # Follower optimization
├── plotting/           # Plotting utilities
├── monte_carlo/        # Monte Carlo simulation functions
└── simulation_parameter/ # Parameter configuration

results/                # Simulation results and plots
├── plots_globecom/     # Publication-ready plots
├── vary_parameters/    # Parameter study results
├── convergence/        # Convergence analysis results
├── scenario_barplot/   # Scenario comparison plots
└── compare_schemes/    # Scheme comparison results

data/                   # Data files
├── raw/               # Raw data files
└── processed/         # Processed data files
`

## Usage Guide

### Running Simulations

1. **Main Simulation**:
   `matlab
   run('main.m')  % Interactive menu
   % or directly:
   run('src/simulations/run_globecom_simulation.m')
   `

2. **Parameter Studies**:
   `matlab
   run('src/simulations/vary_parameters/run_varcomplexity.m')
   run('src/simulations/vary_parameters/run_varbandwidth.m')
   run('src/simulations/vary_parameters/run_varpower.m')
   `

3. **Testing**:
   `matlab
   run('src/tests/start_compare_schemes.m')
   run('src/tests/start_check_values_schemes.m')
   `

### Configuration

Simulation parameters are configured in unctions/simulation_parameter/:
- System parameters (K users, L_max iterations)
- Channel parameters
- Compression constraints
- Convergence tolerances

### Results Analysis

Results are automatically saved to the esults/ directory:
- Plots are saved in publication-ready formats (.eps, .fig)
- Data is saved in .mat format for further analysis
- Results are organized by study type and parameters

## Dependencies

- MATLAB R2019b or later
- CVX optimization toolbox
- MOSEK solver (recommended for performance)
- Statistics and Machine Learning Toolbox

## Key Algorithms

### Stackelberg Game Formulation

The optimization problem is formulated as a Stackelberg game where:
- **Leader**: Optimizes bandwidth allocation and processing frequencies
- **Followers**: Optimize compression ratios and transmission rates

### Optimization Variables

- andwidth_k: Bandwidth allocation for user k
- ate_k: Transmission rate for user k  
- compression_ratio_k: Compression ratio for user k
- processing_freq_server_k: Server processing frequency for user k

### Constraints

- Distortion constraints
- Bandwidth limitations
- Processing capacity constraints
- Compression ratio bounds

## Performance Metrics

- **Total Transmission Time**: Primary optimization objective
- **Distortion Measure**: Quality constraint
- **Utility**: System utility function
- **Convergence**: Iteration count and convergence rate

## Troubleshooting

### Common Issues

1. **CVX Solver Issues**: Ensure MOSEK is properly installed
2. **Memory Issues**: Reduce MC_max for Monte Carlo simulations
3. **Convergence Issues**: Adjust convergence tolerance parameters

### Debugging

- Enable sim_struct.sim_setting.plot_iter_result = true for iteration plots
- Use sim_struct.sim_setting.print_final_result = true for detailed output
- Check parameter ranges and constraints

## Contributing

When adding new features:
1. Follow the existing directory structure
2. Add appropriate documentation
3. Include test scripts for new functionality
4. Update this documentation as needed
