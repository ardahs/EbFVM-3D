function [options] = nsolver_createOptions(solverType)
    % Create structure collecting standard options for nsolver algorithms
    %
    % Args:
    %     solverType: type of the solver
    %
    %     - 'newton-direct'
    %     - 'newton-krylov'
    %     - 'newton-broyden'
    %
    % Returns:
    %     options: data structure with options for nsolver algorithms

    %% Create problem definition for nsolver algorithms
    switch solverType
        % Newton's method with direct factorization of Jacobians
        case 'newton-direct'
            options = nsold_createOptions();
            % Inexact Newton-Krylov methods without matrix storage
        case 'newton-krylov'
            options = nsoli_createOptions();
        case 'newton-broyden'          % Broyden's method (NOT WORKING)
            options = brsola_createOptions();
        otherwise
            error('Unknown Newton''s solver');
    end

end
