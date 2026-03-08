function saveimg(fig, filename, dir, figType)
    DEFAULT_DIR = 'Res';
    DEFAULT_TYPE = '.png';
    if nargin < 3
        dir = DEFAULT_DIR;
    end
    if nargin < 4
        figType = DEFAULT_TYPE;
    end
    if ~exist(dir, 'dir')
        mkdir(dir);
    end
    if isstring(filename)
        saveas(fig, fullfile(dir, filename + figType));
    else
        saveas(fig, fullfile(dir, [filename, figType]));
    end
end