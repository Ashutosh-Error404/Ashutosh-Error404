function test_path_optimum()
    [z, x] = path_optimum([5; 9; 5]);
    assert(z == 10 && isequal(x, logical([1 0 1])));
    [z, x] = path_optimum([]);
    assert(z == 0 && isempty(x));
    [z, x] = path_optimum([7 7]);
    assert(z == 7 && isequal(x, logical([0 1])));
    invalid = {NaN, Inf, 0.5, 1i, eye(2), [flintmax 1], int32(1)};
    for k = 1:numel(invalid)
        rejected = false;
        try
            path_optimum(invalid{k});
        catch e
            rejected = strncmp(e.identifier, 'path_optimum:', 13);
        end
        assert(rejected);
    end
    disp('MATLAB-compatible unit checks passed');
end
