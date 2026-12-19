function [influence, subsets, baselineRMS, fullRMS] = mineral_rms_tables(spec, lib)
% Match specview2 with atmosphere OFF and fitted coefficients held fixed.
% Use the first fitted spectrum, as in the viewer. No refitting is performed.
target = spec.rematm(:,1);
offset = sum(spec.coeff(:,1));
names = string(spec.groupnames(1:12));
names = names(:);
contributions = zeros(numel(target), numel(names));
for g = 1:numel(names)
    idx = strmatch(char(names(g)), lib.group); %#ok<MATCH>
    spectra = reshape(lib.data(idx,:,:), numel(idx), []);
    contributions(:,g) = (spec.coeff(idx,1)' * (spectra - 1))';
end
rmsError = @(prediction) sqrt(mean((target - prediction).^2));
baselineRMS = rmsError(offset);
fullModel = offset + sum(contributions,2);
fullRMS = rmsError(fullModel);
alone = zeros(numel(names),1);
without = alone;
for g = 1:numel(names)
    alone(g) = rmsError(offset + contributions(:,g));
    without(g) = rmsError(fullModel - contributions(:,g));
end
influence = table(names, spec.groupcoeff(1:12,1), alone, ...
    baselineRMS-alone, without, without-fullRMS, ...
    'VariableNames', {'Group','Coefficient','RMS_alone', ...
    'Improvement_from_baseline','RMS_without','Increase_when_removed'});
influence = sortrows(influence,'Increase_when_removed','descend');

% Exhaustively compare all 4096 subsets of the 12 surface groups.
best = inf(numel(names)+1,1);
selected = strings(numel(names)+1,1);
for mask = 0:(2^numel(names)-1)
    keep = logical(bitget(mask,1:numel(names)));
    k = nnz(keep);
    score = rmsError(offset + sum(contributions(:,keep),2));
    if score < best(k+1)
        best(k+1) = score;
        selected(k+1) = strjoin(names(keep), ', ');
    end
end
subsets = table((0:numel(names))', best, best-fullRMS, selected, ...
    'VariableNames', {'Number_of_groups','Best_RMS','Above_full_RMS','Groups'});
end
