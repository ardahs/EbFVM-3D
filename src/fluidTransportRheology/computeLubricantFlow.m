function [bs_grid_cfd_3d] = ...
    computeLubricantFlow(bs_grid_cfd_2d, bs_grid_cfd_3d, bs_models)
    % Evaluate the fluid flow in the cartesian and curvilinear grid systems

    %% Update local kinematic of the lubricant film in cartesian grid
    bs_grid_cfd_3d = updateCartesianFlow(bs_grid_cfd_2d, bs_grid_cfd_3d, bs_models);

    %% Update local kinematic of the lubricant film in curvilinear grid
    bs_grid_cfd_3d = updateCurvilinearFlow(bs_grid_cfd_2d, bs_grid_cfd_3d, bs_models);

end
