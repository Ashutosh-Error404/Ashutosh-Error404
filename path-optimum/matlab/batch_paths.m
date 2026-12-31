function batch_paths(source, target)
% Read the same plain-text cases as the Lean executable.
    f = fopen(source, 'r');
    assert(f >= 0);
    closeInput = onCleanup(@() fclose(f));
    g = fopen(target, 'w');
    assert(g >= 0);
    closeOutput = onCleanup(@() fclose(g));
    while true
        line = fgetl(f);
        if ~ischar(line)
            break
        end
        weights = sscanf(line, '%f');
        [score, mask] = path_optimum(weights);
        fprintf(g, '%.0f|%s\n', score, char(double(mask) + 48));
    end
end
