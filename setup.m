% SETUP  Add the simulator source folder to the path.
%   Run this once per session (MATLAB or Octave) before calling the library:
%       setup
%       ber = simulateBER(16, 0:2:14);

addpath(fullfile(fileparts(mfilename('fullpath')), 'src'));
fprintf('digital-comms-simulator: src/ added to path.\n');
