function [x, u, r] = heat1d(N, steps, T, alpha, initial, scheme)
%HEAT1D Solve u_t = alpha*u_xx on [0,1] with zero Dirichlet boundaries.
% N counts uniform subintervals. Only the final state is retained.
    validateattributes(N, {'double'}, {'scalar','real','finite','integer','>=',2});
    validateattributes(steps, {'double'}, {'scalar','real','finite','integer','positive'});
    validateattributes(T, {'double'}, {'scalar','real','finite','positive'});
    validateattributes(alpha, {'double'}, {'scalar','real','finite','positive'});
    x = linspace(0, 1, N+1)';
    v = initial(x(2:N));
    validateattributes(v, {'double'}, {'size',[N-1 1],'real','finite'});
    r = alpha * T * N^2 / steps;
    if ~isfinite(r)
        error('heat1d:range', 'Nonfinite diffusion number.');
    end
    e = ones(N-1,1);
    D = spdiags([e -2*e e], -1:1, N-1, N-1);
    I = speye(N-1);
    switch scheme
        case 'cn'
            % Factor once. A = R' * R is symmetric positive definite.
            R = chol(I - (r/2)*D);
            B = I + (r/2)*D;
            for j = 1:steps
                v = R \ (R' \ (B*v));
            end
        case 'ftcs'
            if r > 0.5
                error('heat1d:unstable', 'FTCS requires alpha*dt/dx^2 <= 1/2.');
            end
            B = I + r*D;
            for j = 1:steps
                v = B*v;
            end
        otherwise
            error('heat1d:scheme', 'Use cn or ftcs.');
    end
    u = [0; v; 0];
end
