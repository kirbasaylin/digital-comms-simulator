function q = qfun(x)
%QFUN  Gaussian Q-function, Q(x) = P(N(0,1) > x), via the error function.
%   q = QFUN(x) = 0.5 * erfc(x / sqrt(2)). Elementwise. erfc is a base
%   language built-in, so this avoids the Communications Toolbox qfunc().

    q = 0.5 * erfc(x / sqrt(2));
end
