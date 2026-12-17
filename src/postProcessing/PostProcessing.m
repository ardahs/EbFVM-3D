function PostProcessing(info_sim)
    % Post-process and visualise solution fields
    %
    % This routine extracts the main 2D and mid-plane 3D solution variables,
    % rescales them to physical units, and plots them over the computational domain
    %
    % Fields displayed:
    %
    % 1. Film thickness
    % 2. Hydrodynamic pressure
    % 3. Mid-plane fluid temperature
    % 4. Lubricant fraction

    %% Red-white-blue colormap
    cmap = [
            0.0235    0.1804    0.3804
            0.1333    0.3961    0.6784
            0.2588    0.5843    0.7569
            0.5765    0.7725    0.8627
            0.8353    0.8863    0.9412
            0.9608    0.9765    0.9529
            0.9961    0.8588    0.7882
            0.9686    0.6471    0.5020
            0.8431    0.3725    0.3059
            0.7098    0.0902    0.1843
            0.4078    0.0039    0.1137
           ];

    %% Extract simulation structures
    d2 = info_sim.BSGridCFD.BSGridCFD_2D;
    d3 = info_sim.BSGridCFD.BSGridCFD_3D;
    m  = info_sim.BSModels.modelBearing;

    %% Extract 2D nodal fields

    coords_2d  = d2.nodes.coords;
    faces_2d   = d2.elements.nodesConnec;

    film_thk   = d2.nodes.H2H1   .* (m.parametersBearing.radialClearance ./ 1e-6);
    p_hydro    = d2.nodes.pHydro .* (m.dimensionless.df_p ./ 1e6);
    theta     = d2.nodes.thetaHydro;

    %% Scale coordinates to physical dimensions
    r_mm = m.parametersBearing.bearingRadius * 1e3;
    w_mm = 0.5 * m.parametersBearing.bearingWidth * 1e3;
    xy   = [coords_2d(:, 1) * r_mm, coords_2d(:, 2) * w_mm];

    %% Extract mid-plane temperature field from the 3D mesh
    z               = d3.nodes.coords(:, 3);
    mid_z            = 0.5;
    abs_differences  = abs(z - mid_z);
    min_difference   = min(abs_differences);
    mid_plane_indices = find(abs_differences == min_difference);

    if length(mid_plane_indices) > length(coords_2d(:, 1))
        upper_indices = mid_plane_indices(z(mid_plane_indices) > mid_z);

        if ~isempty(upper_indices)
            mid_plane_indices = upper_indices;
        else
            mid_plane_indices = mid_plane_indices(1:length(coords_2d(:, 1)));
        end
    end

    if isempty(mid_plane_indices)
        error('No nodes found near the mid-plane.');
    end

    t_field = d3.nodes.T_fluid(mid_plane_indices);

    %% Define fields to be plotted
    data = {
            film_thk,  'Film thickness ($\mu$m)',           '$h$ ($\mu$m)'
            p_hydro,   'Hydrodynamic pressure (MPa)',       '$p$ (MPa)'
            t_field,   'Mid-plane temperature ($^\circ$C)', '$T$ ($^\circ$C)'
            theta,    'Lubricant fraction ($-$)',          '$\theta$ (–)'
           };

    %% Create figure and tiled layout
    figure('Color', 'w', 'Units', 'normalized', 'Position', [0.1 0.3 0.5 0.5]);
    tiledlayout(2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');

    %% Plot all fields
    for k = 1:4
        nexttile;

        patch('Vertices', [xy, data{k, 1}], ...
              'Faces', faces_2d, ...
              'EdgeColor', 'k', ...
              'FaceColor', 'interp', ...
              'FaceVertexCData', data{k, 1});

        view(0, 90);
        colormap(cmap);
        axis("tight");

        cb = colorbar;
        set(cb, 'TickLabelInterpreter', 'latex');

        title(data{k, 2}, 'Interpreter', 'latex', 'FontSize', 15);
        xlabel('$x$ (mm)', 'Interpreter', 'latex', 'FontSize', 15);
        ylabel('$y$ (mm)', 'Interpreter', 'latex', 'FontSize', 15);

        set(gca, 'View', [0 90], 'Colormap', cmap, ...
            'Box', 'on', 'Color', 'none', 'LineWidth', 0.5, 'TickDir', 'in', ...
            'FontSize', 13, ...
            'XGrid', 'off', 'XLimitMethod', 'tight', ...
            'YGrid', 'off', 'YLimitMethod', 'tight', ...
            'ZGrid', 'off', 'ZLimitMethod', 'tickaligned');
    end

end
