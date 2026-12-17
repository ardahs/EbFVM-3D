function [problem] = brsola_createAuxiliar(problem)
    % Create structure collecting auxiliar variables for the nsold algorithm
    %
    % Args:
    %     problem: data structure with the problem definition
    %
    % Returns:
    %     problem: updated data structure with the problem definition

    %% Auxiliar variable
    maxdim_broyden = problem.options.maxdimBroyden;

    %% General variables
    auxiliar.iteration = 0;
    auxiliar.nbroy     = 0;
    auxiliar.funcEval  = 0;
    auxiliar.exitflag  = 1;

    %% Initial iterate and compute the stop tolerance
    auxiliar.n        = length(problem.x0);
    auxiliar.xc       = problem.x0;
    auxiliar.fc       = feval(problem.fun, problem.x0);
    auxiliar.funcEval = auxiliar.funcEval + 1;
    auxiliar.fnrm     = norm(auxiliar.fc);
    auxiliar.fnrmo    = 1;
    auxiliar.stop_tol = (problem.options.TolFunAbs + problem.options.TolFunRel * ...
        auxiliar.fnrm);

    %% Direction and step
    auxiliar.step        = zeros(auxiliar.n, maxdim_broyden);
    auxiliar.step_norm   = zeros(maxdim_broyden, 1);
    auxiliar.lambda_hist = ones(maxdim_broyden, 1);

    %% Update structure problem
    problem.auxiliar = auxiliar;

end
