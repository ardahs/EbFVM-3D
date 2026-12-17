function [z, func_eval] = nsoli_dirder(problem, xc, w, fc, func_eval)
    % Compute a finite difference directional derivative ( approximate f'(xc)w )
    %
    % (Kelley, C.T., Solving Nonlinear Equations with Newton's Method)
    %
    % Args:
    %     problem: data structure with the problem definition
    %     xc: current point solution
    %     w: direction
    %     fc: current function solution
    %     func_eval: function evaluation count
    %
    % Returns:
    %     func_eval: updated function evaluation count
    %
    % Note:
    %     C. T. Kelley, April 1, 2003. This code comes with no guarantee or warranty of
    %     any kind.

    %% Internal control parameters
    epsnew   = problem.options.FinDiffRelStep;
    typical_x = problem.options.TypicalX;
    n        = problem.auxiliar.n;

    %% Scale the step
    if norm(w) == 0
        z = zeros(n, 1);
        return
    end

    %% Now scale the difference increment.
    xs = (xc' * w) / norm(w);
    if xs ~= 0e0
        epsnew = epsnew * max(abs(xs), typical_x) * sign(xs);
    end
    epsnew = epsnew / norm(w);

    %% del and f1 could share the same space if storage is more important than clarity.
    del      = xc + epsnew * w;
    f1       = feval(problem.fun, del);
    func_eval = func_eval + 1;
    z        = (f1 - fc) / epsnew;

end
