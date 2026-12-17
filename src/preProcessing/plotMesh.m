function plotMesh(info_sim, geometry_name)
    % Plot selected mesh
    %
    % Args:
    %     info_sim: The simulation information struct
    %     geometry_name: The geometry name shown in the plot title

    d2       = info_sim.BSGridCFD.BSGridCFD_2D;
    coords_2d = d2.nodes.coords;
    faces_2d  = d2.elements.nodesConnec;

    m    = info_sim.BSModels.modelBearing;
    r_mm = m.parametersBearing.bearingRadius * 1e3;
    w_mm = 0.5 * m.parametersBearing.bearingWidth * 1e3;
    xy   = [coords_2d(:, 1) * r_mm, coords_2d(:, 2) * w_mm];

    figure('Color', 'w', 'Units', 'normalized', 'Position', [0.1 0.3 0.3 0.3]);
    patch('Vertices', [xy, zeros(size(xy, 1), 1)], ...
          'Faces', faces_2d, ...
          'FaceColor', 'none', ...
          'EdgeColor', 'k', ...
          'LineWidth', 0.5);

    view(0, 90);
    axis("equal", "tight");
    box("on");

    title(sprintf('%s Mesh', geometry_name), 'Interpreter', 'none', 'FontSize', 14);
    xlabel('$x$ (mm)', 'Interpreter', 'latex', 'FontSize', 14);
    ylabel('$y$ (mm)', 'Interpreter', 'latex', 'FontSize', 14);

    set(gca, 'TickDir', 'in', 'FontSize', 12);

    drawnow;
end
