function subgradient_out = subgradient_follower(compression_ratio, mu_transmission)
%SUBGRADIENT_FOLLOWER Returns the subgradient used by the follower based on
%the compression ratio and the auxiliary variable mu
%   INPUT:
%   -> compression_ratio = the compression ratio
%   -> mu_transmission = the auxiliary variable mu
%
%	OUTPUT:
%   -> subgradient_out = the subgradient vector (2x1)
    
    subgradient_out = [1 - compression_ratio; 1./mu_transmission - compression_ratio];
end

