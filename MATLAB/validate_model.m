function validate_model
% Exercise the saved diagram without replacing it or changing its parameters.
mdl = 'SolarGrid';
wasOpen = bdIsLoaded(mdl);
load_system(mdl);
if ~wasOpen
    cleanup = onCleanup(@() close_system(mdl,0));
end
chart = sfroot().find('-isa','Stateflow.EMChart','Path',[mdl '/Boost_MPPT']);
assert(strcmp(strtrim(strrep(chart.Script,char(13),'')), ...
    strtrim(strrep(fileread('plant.m'),char(13),''))), 'Diagram differs from plant.m');
summary = [];
for sw = 0:1
    for sun = [0.6 0.8 1.0]
        simIn = Simulink.SimulationInput(mdl);
        simIn = simIn.setBlockParameter([mdl '/Switching'],'Value',num2str(sw));
        simIn = simIn.setBlockParameter([mdl '/Sun'],'After',num2str(sun));
        out = sim(simIn);
        x = out.trace.Data;
        t = out.trace.Time;
        assert(size(x,1)==600001 && all(isfinite(x),'all'));
        assert(all(x(:,6)>=0.30 & x(:,6)<=0.70) && min(x(:,2))>=0);
        assert(max(x(:,2))<25);
        % Integrate all 1000 samples per millisecond before decimation.
        avg = squeeze(mean(reshape(x(1:end-1,:),1000,600,6),1));
        if sun==0.6
            tab = array2table([(0:599)' avg], 'VariableNames', ...
                {'start_ms','vin_V','inductor_A','pv_W','bus_V','output_W','duty'});
            writetable(tab,sprintf('../Results/averages%d.csv',sw));
        end
        target = 120*(sun/19)^(1/18)*10.5*sun*18/19;
        steady = mean(avg(521:600,:),1);
        tracking = steady(3)/target;
        eta = steady(5)/steady(3);
        assert(tracking>0.97 && tracking<=1.00001 && eta>0.90 && eta<1);
        summary(end+1,:) = [sw sun target steady(3) steady(5) tracking eta max(x(:,2))];
        fprintf('Mode %d  G %.1f  MPPT %.3f%%  converter %.3f%%  peak %.2f A\n', ...
            sw,sun,100*tracking,100*eta,max(x(:,2)));
    end
end
assert(max(abs(summary(1:3,5)-summary(4:6,5)))<1);
writetable(array2table(summary,'VariableNames', ...
    {'switching','sun_pu','ideal_mpp_W','pv_W','output_W','tracking','efficiency','peak_A'}),'../Results/sweep.csv');
end
