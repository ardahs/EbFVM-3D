function [options] = nsolver_createOptions(solver_type)
    % Create structure collecting standard options for nsolver algorithms
    %
    % Args:
    %     solver_type: type of the solver
    %
    %     - 'newton-direct'
    %     - 'newton-krylov'
    %     - 'newton-broyden'
    %
    % Returns:
    %     options: data structure with options for nsolver algorithms

    %% Create problem definition for nsolver algorithms
    switch solver_type
        case 'newton-direct' % Newton's method with direct factorization of Jacobians
            options = nsold_createOptions();
        case 'newton-krylov'  % Inexact Newton-Krylov methods without matrix storage
            options = nsoli_createOptions();
        case 'newton-broyden'  % Broyden's method (NOT WORKING)
            options = brsola_createOptions();
        otherwise
            error('Unknown Newton''s solver');
    end

end
