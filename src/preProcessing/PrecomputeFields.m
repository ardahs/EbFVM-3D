function info_sim = PrecomputeFields(info_sim)
    % Precompute simulation fieds

    %% Auxilary variables
    bs_models     = info_sim.BSModels;
    bs_grid_cfd_2d = info_sim.BSGridCFD.BSGridCFD_2D;
    bs_grid_cfd_3d = info_sim.BSGridCFD.BSGridCFD_3D;

    %% Set static calculation inputs
    bs_models = updateSurfaceVelocity(bs_models);

    %% Set initial film thickness
    [bs_grid_cfd_2d, bs_grid_cfd_3d] = ...
        initialFilmThickness(bs_grid_cfd_2d, bs_grid_cfd_3d, ...
        bs_models);

    %% Update dimensionless parameters
    bs_models = Dimensionless_parameters(bs_models);

    %% Preallocate THL fields
    bs_grid_cfd_3d = initialiseFields(bs_grid_cfd_2d, bs_grid_cfd_3d, ...
        info_sim.BSModels);

    %% Update solutions
    info_sim.BSModels               = bs_models;
    info_sim.BSGridCFD.BSGridCFD_2D = bs_grid_cfd_2d;
    info_sim.BSGridCFD.BSGridCFD_3D = bs_grid_cfd_3d;

end
