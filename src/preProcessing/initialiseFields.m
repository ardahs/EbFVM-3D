function bs_grid_cfd_3d = initialiseFields(bs_grid_cfd_2d, bs_grid_cfd_3d, bs_models)
    % Initialise parameter fields

    %% Auxiliary variables
    num_nodes_2d = size(bs_grid_cfd_2d.nodes.coords, 1);
    num_nodes_3d = num_nodes_2d * bs_grid_cfd_3d.ExtrusionNodes.ZNodesFluid;

    %% Initialise three-dimensional fields
    % Lubricant rheology
    bs_grid_cfd_3d.nodes.mu  = ones(num_nodes_3d, 1, 1) .* bs_models.modelRheology.mu_0;
    bs_grid_cfd_3d.nodes.rho = ...
        ones(num_nodes_3d, 1, 1) .* bs_models.modelRheology.rho_0;
    bs_grid_cfd_3d.nodes.k   = ones(num_nodes_3d, 1, 1) .* bs_models.modelRheology.k_0;
    bs_grid_cfd_3d.nodes.cp  = ones(num_nodes_3d, 1, 1) .* bs_models.modelRheology.cp_0;
    % Thermal properties
    bs_grid_cfd_3d.nodes.T_fluid = ones(num_nodes_3d, 1, 1) .* ...
        bs_models.modelThermal.T_supply;

end
