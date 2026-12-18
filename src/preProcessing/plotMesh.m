function plotMesh(InfoSim, geometryName)
    % Plot selected mesh
    %
    % Args:
    %     InfoSim: The simulation information struct
    %     geometryName: The geometry name shown in the plot title

    D2       = InfoSim.BSGridCFD.BSGridCFD_2D;
    coords2D = D2.nodes.coords;
    faces2D  = D2.elements.nodesConnec;

    M    = InfoSim.BSModels.modelBearing;
    R_mm = M.parametersBearing.bearingRadius * 1e3;
    W_mm = 0.5 * M.parametersBearing.bearingWidth * 1e3;
    XY   = [coords2D(:, 1) * R_mm, coords2D(:, 2) * W_mm];

    figure('Color', 'w', 'Units', 'normalized', 'Position', [0.1 0.3 0.3 0.3]);
    patch('Vertices', [XY, zeros(size(XY, 1), 1)], ...
          'Faces', faces2D, ...
          'FaceColor', 'none', ...
          'EdgeColor', 'k', ...
          'LineWidth', 0.5);

    view(0, 90);
    axis("equal", "tight");
    box("on");

    title(sprintf('%s Mesh', geometryName), 'Interpreter', 'none', 'FontSize', 14);
    xlabel('$x$ (mm)', 'Interpreter', 'latex', 'FontSize', 14);
    ylabel('$y$ (mm)', 'Interpreter', 'latex', 'FontSize', 14);

    set(gca, 'TickDir', 'in', 'FontSize', 12);

    drawnow;
end
