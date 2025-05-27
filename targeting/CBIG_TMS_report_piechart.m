function CBIG_TMS_report_piechart(lh_labels, rh_labels, colors)
    num_networks = length(unique([lh_labels; rh_labels])) - 1;

    orig_networks = {'SalVenAttnB', 'ContA', 'VisualA', 'Language', 'DorsAttnA', 'ContC', 'DefaultA', 'ContB', 'SalVenAttnA', 'VisualB', 'SomMotA', 'DefaultB', 'DefaultC', 'SomMotB', 'DorsAttnB', 'Aud', 'VisualC'};
    reorder_networks = {{'DefaultC', 'DefaultB', 'DefaultA'}, {'ContC', 'ContB', 'ContA'}, {'Language'}, {'SalVenAttnB', 'SalVenAttnA'}, {'DorsAttnB', 'DorsAttnA'}, {'Aud', 'SomMotB', 'SomMotA'}, {'VisualC', 'VisualB', 'VisualA'}};
    [Index, major_grid, minor_grid,network_order_name] = CBIG_TMS_reorder_networks(num_networks, orig_networks, reorder_networks);
    major_grid = [0 major_grid] + 1;
    %major_grid = major_grid + 1;
    % calculate the size of each networks
    network_sizes = zeros(1, num_networks);
    for i = 1:num_networks
        network_sizes(i) = sum(ismember(lh_labels, i)) + sum(ismember(rh_labels, i));
    end

    % reorder the network sizes
    network_sizes = network_sizes(Index);
    % reorder the colors
    colors = colors(Index, :);

    percentages = network_sizes / sum(network_sizes) * 100;
    angles = [0 cumsum(percentages) / 100 * 360];
    labels = arrayfun(@(x) sprintf('%.1f', x), percentages, 'UniformOutput', false);
    % create a pie chart
    % Plot the brain mesh in two different views
    width = 3.3;   % in inches
    height = 3.3;  % in inches
    dpi = 300;   % resolution
    fig = figure('Units', 'inches', 'Position', [1, 1, width, height], ...
                'PaperUnits', 'inches', 'PaperPosition', [0, 0, width, height], ...
                'Color', 'w','Visible', 'off');
    set(gca, 'Color', 'w');
    set(gca, 'Position', [0.05 0.05 0.9 0.88]);
    % Draw wedges
    hold on;
    axis equal;
    axis off;

    % draw a circle outside the pie chart
    r1 = 1.04;  % Extend slightly beyond pie radius (1)
    plot(r1*cos(linspace(0, 2*pi, 100)), r1*sin(linspace(0, 2*pi, 100)), 'color', [0.3 0.3 0.3], 'LineWidth', 2);

    for i = 1:num_networks
        % if i in major_grid
        if ismember(i, major_grid)
            % Draw the boundary line longer than the pie chart radius
            % to make it more visible
            boundary_angle = deg2rad(angles(i));           
            plot([0 (r1+0.1) * cos(boundary_angle)], [0 (r1+0.1) * sin(boundary_angle)], ...
                'w', 'LineWidth', 6);
        end

    end
    % Draw the pie chart wedges
    scale = 1;
    for i = 1:num_networks
        theta = linspace(angles(i), angles(i+1), 100);
        theta_rad = deg2rad(theta);

        x = [0 scale*cos(theta_rad)];
        y = [0 scale*sin(theta_rad)];
        fill(x, y, colors(i,:), 'EdgeColor', 'w', 'LineWidth', 1);

        % Add label for each pie slice
        midpoint_angle = deg2rad((angles(i) + angles(i+1)) / 2); % Midpoint angle
        % get tangent of midpoint angle
        rotation_degree = rad2deg(midpoint_angle - pi/2);
        label_radius = scale + 0.1; % Slightly beyond the pie chart radius
        label_x = label_radius * cos(midpoint_angle);
        label_y = label_radius * sin(midpoint_angle);
        text(label_x, label_y, labels{i}, 'HorizontalAlignment', 'center', ...
            'VerticalAlignment', 'middle', 'Rotation', rotation_degree, 'FontSize', 10, 'Color', 'k');

    end

    fill(0.1*cos(linspace(0, 2*pi, 100)), 0.1*sin(linspace(0, 2*pi, 100)), 'w', 'EdgeColor', 'none');
    title('Network Sizes (%)', 'FontSize', 11, 'Color', 'k');
end
    %h = pie(network_sizes, labels);
    %ax = gca;
    %ax.Colormap = colors;
    %set(findobj(h, 'Type', 'Patch'), 'LineWidth', 2);