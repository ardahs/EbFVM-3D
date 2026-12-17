function [p_hydro, theta_hydro] = ...
    sorSolver_FVMbE_JFO(p_hydro, theta_hydro, ja, a_p_bc, ...
    a_theta_bc, b_bc, pcav, w_p_hydro, w_theta_hydro, max_iter, tol)
    % Solve linear system of equation using Successive Over Relaxation (SOR)

    %% Initialisation
    epsilon       = 1e-30;
    num_nodes      = size(p_hydro, 2);
    p_hydro_old     = p_hydro;
    theta_hydro_old = theta_hydro;

    %% Start iterations
    for num_iter = 1:max_iter
        for oe = 1:2
            for p = oe:2:num_nodes
                % Calculate pressure
                bp_res = b_bc(1, p);
                for i_p = ja(1, p):(ja(1, p + 1) - 1)
                    bp_res = bp_res - (a_p_bc(1, i_p) * p_hydro(1, ja(1, i_p))) + ...
                        (a_theta_bc(1, i_p) * theta_hydro(1, ja(1, i_p)));
                end
                p_hydro_aux       = ((bp_res + a_theta_bc(1, p)) / a_p_bc(1, p));
                p_hydro(1, p) = ((w_p_hydro * p_hydro_aux) + (1 - w_p_hydro) * ...
                    p_hydro(1, p));
                theta_hydro(1, p) = 1;
                % Check cavitation
                if ((p_hydro_aux * a_p_bc(1, p)) > (a_p_bc(1, p) * pcav)) && ...
                    (p_hydro(1, p) < pcav)
                    theta_hydro(1, p) = ((w_theta_hydro / a_theta_bc(1, p)) * ...
                        ((a_p_bc(1, p) * pcav) - bp_res) + (1 - w_theta_hydro) * ...
                        theta_hydro(1, p));
                    p_hydro(1, p)     = pcav;
                end
            end
        end
        % Compute error (relative error 2, less accurate and faster)
        error_p_hydro = ((norm(p_hydro - p_hydro_old)) * ((norm(p_hydro)) / ...
            ((norm(p_hydro) + epsilon)^2)));
        error_dtheta_hydro = ((norm(theta_hydro - theta_hydro_old)) * ...
            ((norm(theta_hydro)) / ((norm(theta_hydro) + epsilon)^2)));
        max_error          = error_p_hydro + error_dtheta_hydro;
        % Check error
        if max_error <= tol
            return
        else
            p_hydro_old     = p_hydro;
            theta_hydro_old = theta_hydro;
        end
    end

end
