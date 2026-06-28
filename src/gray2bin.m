function b = gray2bin(g)
%GRAY2BIN  Convert a binary-reflected Gray code value to its binary value.
%   b = GRAY2BIN(g) returns the natural binary integer whose Gray code is g.
%   Works elementwise on non-negative integer arrays. No toolbox required.
%
%   Example:  gray2bin([0 1 2 3]) -> [0 1 3 2]
%
%   The mapping is its own conceptual inverse of i XOR (i>>1); see GRAYMAP.

    b = g;
    mask = bitshift(g, -1);
    while any(mask(:) > 0)
        b = bitxor(b, mask);
        mask = bitshift(mask, -1);
    end
end
