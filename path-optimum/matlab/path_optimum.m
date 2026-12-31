function [score, selected] = path_optimum(weights)
%PATH_OPTIMUM Maximum weight of pairwise nonadjacent positions.
%   Accept a real double vector of integer weights. Return a logical row
%   vector. For equal scores, choose the lexicographically smallest mask.
    if ~isa(weights, 'double') || ~isreal(weights) || ...
       ~(isvector(weights) || isempty(weights)) || ...
       any(~isfinite(weights(:))) || any(weights(:) ~= fix(weights(:)))
        error('path_optimum:input', 'Expected a vector of finite integer doubles.');
    end
    n = numel(weights);
    if any(abs(weights(:)) > floor(flintmax / max(1, n)))
        error('path_optimum:precision', 'Input exceeds the safe integer bound.');
    end
    % best(i) is the optimum over i:n. Two sentinel zeros handle the end.
    best = zeros(1, n + 2);
    for i = n:-1:1
        best(i) = max(best(i+1), weights(i) + best(i+2));
    end
    % Recover a witness by following only strict improvements.
    selected = false(1, n);
    i = 1;
    while i <= n
        selected(i) = best(i) > best(i+1);
        i = i + 1 + selected(i);
    end
    score = best(1);
end
