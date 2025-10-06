function subgradient_out = subgradient_follower(compression_ratio, mu_transmission)
%SUBGRADIENT_FOLLOWER Calculate subgradient for follower's constraints
%   This function computes the subgradient of the constraint functions
%   in the follower's optimization problem. The subgradient is used in
%   the Lagrange function to incorporate constraint violations.
%
%   INPUT:
%   -> compression_ratio - Compression ratio β (scalar)
%   -> mu_transmission - Auxiliary variable μ (scalar)
%
%   OUTPUT:
%   -> subgradient_out - Subgradient vector (2x1 vector)
%
%   FORMULA:
%   g = [1 - β; 1/μ - β]
%   where:
%   - First component: constraint on compression ratio (β ≤ 1)
%   - Second component: constraint on auxiliary variable (μ ≥ 1/β)
%
%   NOTE: This represents the gradient of the constraint functions
%   used in the follower's Lagrange optimization.
%
%   NOTE: This documentation was enhanced using AI assistance.
    
    % Calculate subgradient components for constraint functions
    % g1 = 1 - β (compression ratio constraint)
    % g2 = 1/μ - β (auxiliary variable constraint)
    subgradient_out = [1 - compression_ratio; 1./mu_transmission - compression_ratio];
end

