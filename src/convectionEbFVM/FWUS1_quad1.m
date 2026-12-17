function [ac] = FWUS1_quad1(q_c)
    % Calculate convective matrix considering the 1st-order Flow Weighted Upwind Scheme
    % (FWUS)
    % used into the EbFVM discretisation for bilinear quadrangular elements

    %% Auxiliary variables
    epsilon = 1e-30;

    %% Compute coefficient defining flow directions
    alpha_c = (q_c > 0);

    %% Compute local flow ratio
    as      = [0               (1 - alpha_c(1))   0               alpha_c(1)
               alpha_c(2)       0               (1 - alpha_c(2))   0
               0               alpha_c(3)       0               (1 - alpha_c(3))
               (1 - alpha_c(4))   0               alpha_c(4)       0];

    wp      = (as * q_c) ./ (q_c + epsilon);
    lambda_c = max(min(wp, 1), 0);

    %% Compute interpolation matrices
    bs = [1 (-(1 - alpha_c(1)) * lambda_c(1)) 0 (-alpha_c(1) * lambda_c(1))
          (-alpha_c(2) * lambda_c(2)) 1 (-(1 - alpha_c(2)) * lambda_c(2)) 0
          0 (-alpha_c(3) * lambda_c(3)) 1 (-(1 - alpha_c(3)) * lambda_c(3))
          (-(1 - alpha_c(4)) * lambda_c(4)) 0 (-alpha_c(4) * lambda_c(4)) 1];

    cs = [(alpha_c(1) * (1 - lambda_c(1))) ((1 - alpha_c(1)) * (1 - lambda_c(1))) 0 0
          0 (alpha_c(2) * (1 - lambda_c(2))) ((1 - alpha_c(2)) * (1 - lambda_c(2))) 0
          0 0 (alpha_c(3) * (1 - lambda_c(3))) ((1 - alpha_c(3)) * (1 - lambda_c(3)))
          ((1 - alpha_c(4)) * (1 - lambda_c(4))) 0 0 (alpha_c(4) * (1 - lambda_c(4)))];

    ds = [1    0    0   -1
          -1    1    0    0
          0   -1    1    0
          0    0   -1    1];

    im = (bs \ cs);

    %% Calculate convective matrix
    ac = (ds) * (diag(q_c)) * (im);

end
