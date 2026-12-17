function [model_bearing] = Hydrodynamic_ForcesNormal(model_bearing, bs_grid_cfd_2d)
    % Calculate hydrodynamic normal forces

    %% Calculation inputs
    alfab = model_bearing.calculationInputs.alfab;

    %% Dimensionless factors
    df_wx = model_bearing.dimensionless.df_WX;
    df_wy = model_bearing.dimensionless.df_WY;
    df_wz = model_bearing.dimensionless.df_WZ;

    %% Nodes coordinates
    coord = bs_grid_cfd_2d.nodes.coords;

    %% Hydrodynamic forces in the journal (Normalise pressure due to LUBST function)
    p_hydro_j = bs_grid_cfd_2d.nodes.pHydro;

    f_wx_j =  (1 / 4) * (p_hydro_j .* sin(coord(:, 1)));
    f_wy_j = (-1 / 4) * (p_hydro_j .* cos(coord(:, 1)));

    wx_j = bs_grid_cfd_2d.calcMatrices.vectorIntegr.V * f_wx_j;
    wy_j = bs_grid_cfd_2d.calcMatrices.vectorIntegr.V * f_wy_j;
    wz_j = 0;

    model_bearing.results.hydrodynamic.WX_j(1, 1) = ...
        (wx_j * cos(alfab) - wy_j * sin(alfab));
    model_bearing.results.hydrodynamic.WX_j(1, 2) = (df_wx) * ...
        model_bearing.results.hydrodynamic.WX_j(1, 1);

    model_bearing.results.hydrodynamic.WY_j(1, 1) = ...
        (wy_j * cos(alfab) + wx_j * sin(alfab));
    model_bearing.results.hydrodynamic.WY_j(1, 2) = (df_wy) * ...
        model_bearing.results.hydrodynamic.WY_j(1, 1);

    model_bearing.results.hydrodynamic.WZ_j(1, 1) = wz_j;
    model_bearing.results.hydrodynamic.WZ_j(1, 2) = (df_wz) * ...
        model_bearing.results.hydrodynamic.WZ_j(1, 1);

    model_bearing.results.hydrodynamic.W_j = ...
        norm([model_bearing.results.hydrodynamic.WX_j(1, 2), ...
              model_bearing.results.hydrodynamic.WY_j(1, 2), ...
              model_bearing.results.hydrodynamic.WZ_j(1, 2)]);

    %% Hydrodynamic forces in the bearing
    wx_b = -wx_j;
    wy_b = -wy_j;
    wz_b = 0;

    model_bearing.results.hydrodynamic.WX_b(1, 1) = ...
        (wx_b * cos(alfab) - wy_b * sin(alfab));
    model_bearing.results.hydrodynamic.WX_b(1, 2) = (df_wx) * ...
        model_bearing.results.hydrodynamic.WX_b(1, 1);

    model_bearing.results.hydrodynamic.WY_b(1, 1) = ...
        (wy_b * cos(alfab) + wx_b * sin(alfab));
    model_bearing.results.hydrodynamic.WY_b(1, 2) = (df_wy) * ...
        model_bearing.results.hydrodynamic.WY_b(1, 1);

    model_bearing.results.hydrodynamic.WZ_b(1, 1) = wz_b;
    model_bearing.results.hydrodynamic.WZ_b(1, 2) = (df_wz) * ...
        model_bearing.results.hydrodynamic.WZ_b(1, 1);

    model_bearing.results.hydrodynamic.W_b = ...
        norm([model_bearing.results.hydrodynamic.WX_b(1, 2), ...
              model_bearing.results.hydrodynamic.WY_b(1, 2), ...
              model_bearing.results.hydrodynamic.WZ_b(1, 2)]);

end
