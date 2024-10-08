function subgradient_out = subgradient_follower(compression_ratio, mu_transmission)
%SUBGRADIENT_FOLLOWER Summary of this function goes here
%   Detailed explanation goes here
    
    subgradient_out = [1 - compression_ratio; 1./mu_transmission - compression_ratio];
end

