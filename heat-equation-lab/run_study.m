function run_study(outdir)
%RUN_STUDY Archive all nodal values so the error calculation is reproducible.
    if nargin == 0
        outdir = 'results';
    end
    if ~exist(outdir, 'dir')
        mkdir(outdir);
    end
    file = fopen(fullfile(outdir, 'profiles.csv'), 'w');
    assert(file >= 0);
    closeOutput = onCleanup(@() fclose(file));
    fprintf(file, 'scheme,N,steps,x,u\n');
    f = @(x) sin(pi*x) + 0.25*sin(3*pi*x);
    for N = [16 32 64 128 256]
        for method = {'cn','ftcs'}
            scheme = method{1};
            if strcmp(scheme, 'cn')
                steps = N;
            else
                steps = N^2 / 4;
            end
            [x, u] = heat1d(N, steps, 0.1, 1, f, scheme);
            for i = 1:numel(x)
                fprintf(file, '%s,%d,%d,%.17g,%.17g\n', scheme, N, steps, x(i), u(i));
            end
        end
    end
end
