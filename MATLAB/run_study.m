function run_study
mdl='SolarGrid';
assert(~bdIsLoaded(mdl),'Close the open model after saving your work first.');
load_system('simulink');
% Build a separate candidate. Never replace the reviewed model in place.
mdl='SolarGrid_candidate';
assert(~bdIsLoaded(mdl) && ~isfile([mdl '.slx']),'Move the previous candidate before rebuilding.');
new_system(mdl)
cleanup=onCleanup(@() close_system(mdl,0));
set_param(mdl,'Solver','FixedStepDiscrete','FixedStep','1e-6','StopTime','0.6')
add_block('simulink/Sources/Step',[mdl '/Sun'],'Time','0.3','Before','1','After','0.6','SampleTime','1e-6','Position',[35 55 75 95])
add_block('simulink/Sources/Constant',[mdl '/Switching'],'Value','0','SampleTime','1e-6','Position',[35 155 75 185])
add_block('simulink/User-Defined Functions/MATLAB Function',[mdl '/Boost_MPPT'],'Position',[170 25 360 235])
rt=sfroot;
chart=rt.find('-isa','Stateflow.EMChart','Path',[mdl '/Boost_MPPT']);
chart.Script=fileread('plant.m');
add_line(mdl,'Sun/1','Boost_MPPT/1')
add_line(mdl,'Switching/1','Boost_MPPT/2')
add_block('simulink/Signal Routing/Mux',[mdl '/Signals'],'Inputs','6','Position',[450 28 455 232])
for j=1:6
    add_line(mdl,['Boost_MPPT/' num2str(j)],['Signals/' num2str(j)],'autorouting','on')
end
add_block('simulink/Sinks/To Workspace',[mdl '/Trace'],'VariableName','trace','SaveFormat','Timeseries','Position',[520 110 620 150])
add_line(mdl,'Signals/1','Trace/1')
save_system(mdl,[mdl '.slx'])
f=figure('Visible','off','Position',[10 10 1050 750]);
for mode=0:1
    input=Simulink.SimulationInput(mdl);
    input=input.setBlockParameter([mdl '/Switching'],'Value',num2str(mode));
    result=sim(input);
    x=result.trace.Data; t=result.trace.Time;
    assert(all(isfinite(x),'all') && max(x(:,2))<25)
    fprintf('Full trace peak %.3f A\n',max(x(:,2)))
    for k=1:2
        mask=t>=.3*k-.08 & t<.3*k;
        y=mean(x(mask,:));
        fprintf('switch=%d interval=%d Vin=%.3f I=%.3f Pin=%.3f Pout=%.3f eff=%.3f%% peak=%.3f A\n',mode,k,y(1),y(2),y(3),y(5),100*y(5)/y(3),max(x(mask,2)))
        assert(y(3)>[900 490]*double([k==1;k==2]) && y(5)<y(3))
    end
    names={'PV voltage (V)','Inductor current (A)','PV power (W)','Bus (V)','Power to bus (W)','Duty'};
    for j=[1 2 3 6]
        subplot(4,1,min(j,4));hold on
        plot(t(1:101:end),x(1:101:end,j));ylabel(names{j});grid on
    end
    writematrix([t(1:1000:end),x(1:1000:end,:)],sprintf('../Results/trace%d.csv',mode))
end
xlabel('Time (s)');legend('Averaged','Switched')
exportgraphics(f,'../Results/response.png')
end
