function test_heat1d()
    f = @(x) sin(pi*x);
    % A single interior point with r=1/2 diffuses to zero in one FTCS step.
    [x, u, r] = heat1d(2, 1, 0.125, 1, f, 'ftcs');
    assert(isequal(x,[0;0.5;1]) && r == 0.5 && all(u == 0));
    for method = {'cn','ftcs'}
        [~, z] = heat1d(16, 128, 0.1, 1, @(x) zeros(size(x)), method{1});
        assert(all(z == 0));
        [~, a] = heat1d(16, 128, 0.1, 1, f, method{1});
        [~, b] = heat1d(16, 128, 0.1, 1, @(x) -3*f(x), method{1});
        assert(norm(b + 3*a, inf) < 1e-12);
        assert(a(1) == 0 && a(end) == 0);
    end
    reject(@() heat1d(10, 1, 0.1, 1, f, 'ftcs'), 'heat1d:unstable');
    reject(@() heat1d(10, 1, 0.1, 1, f, 'other'), 'heat1d:scheme');
    disp('Boundary, linearity, zero solution and rejection checks passed');
end

function reject(thunk, identifier)
    try
        thunk();
    catch problem
        assert(strcmp(problem.identifier, identifier));
        return
    end
    error('Expected input rejection');
end
