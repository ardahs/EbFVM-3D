function [model_bearing] = Hydrodynamic_MomentsNormal(model_bearing, bs_grid_cfd_2d)
    % Calculate hydrodynamic normal moments

    %% Calculation inputs
    alfab = model_bearing.calculationInputs.alfab;

    %% Dimensionless factors
    df_mx = model_bearing.dimensionless.df_MX;
    df_my = model_bearing.dimensionless.df_MY;
    df_mz = model_bearing.dimensionless.df_MZ;

    %% Nodes coordinates
    coord = bs_grid_cfd_2d.nodes.coords;

    %% Hydrodynamic forces in the journal (Normalise pressure due to LUBST function)
    p_hydro_j = bs_grid_cfd_2d.nodes.pHydro;

    f_mx_j = (1 / 4) * ((coord(:, 2)) .* p_hydro_j .* cos(coord(:, 1)));
    f_my_j = (1 / 4) * ((coord(:, 2)) .* p_hydro_j .* sin(coord(:, 1)));

    mx_j = bs_grid_cfd_2d.calcMatrices.vectorIntegr.V * f_mx_j;
    my_j = bs_grid_cfd_2d.calcMatrices.vectorIntegr.V * f_my_j;
    mz_j = 0;

    model_bearing.results.hydrodynamic.MX_j(1, 1) = ...
        (mx_j * cos(alfab) - my_j * sin(alfab));
    model_bearing.results.hydrodynamic.MX_j(1, 2) = (df_mx) * ...
        model_bearing.results.hydrodynamic.MX_j(1, 1);

    model_bearing.results.hydrodynamic.MY_j(1, 1) = ...
        (my_j * cos(alfab) + mx_j * sin(alfab));
    model_bearing.results.hydrodynamic.MY_j(1, 2) = (df_my) * ...
        model_bearing.results.hydrodynamic.MY_j(1, 1);

    model_bearing.results.hydrodynamic.MZ_j(1, 1) = mz_j;
    model_bearing.results.hydrodynamic.MZ_j(1, 2) = (df_mz) * ...
        model_bearing.results.hydrodynamic.MZ_j(1, 1);

    model_bearing.results.hydrodynamic.M_j = ...
        norm([model_bearing.results.hydrodynamic.MX_j(1, 2), ...
              model_bearing.results.hydrodynamic.MY_j(1, 2), ...
              model_bearing.results.hydrodynamic.MZ_j(1, 2)]);

    %% Hydrodynamic moments in the bearing
    mx_b = -mx_j;
    my_b = -my_j;
    mz_b = 0;

    model_bearing.results.hydrodynamic.MX_b(1, 1) = ...
        (mx_b * cos(alfab) - my_b * sin(alfab));
    model_bearing.results.hydrodynamic.MX_b(1, 2) = (df_mx) * ...
        model_bearing.results.hydrodynamic.MX_b(1, 1);

    model_bearing.results.hydrodynamic.MY_b(1, 1) = ...
        (my_b * cos(alfab) + mx_b * sin(alfab));
    model_bearing.results.hydrodynamic.MY_b(1, 2) = (df_my) * ...
        model_bearing.results.hydrodynamic.MY_b(1, 1);

    model_bearing.results.hydrodynamic.MZ_b(1, 1) = mz_b;
    model_bearing.results.hydrodynamic.MZ_b(1, 2) = (df_mz) * ...
        model_bearing.results.hydrodynamic.MZ_b(1, 1);

    model_bearing.results.hydrodynamic.M_b = ...
        norm([model_bearing.results.hydrodynamic.MX_b(1, 2), ...
              model_bearing.results.hydrodynamic.MY_b(1, 2), ...
              model_bearing.results.hydrodynamic.MZ_b(1, 2)]);

end
