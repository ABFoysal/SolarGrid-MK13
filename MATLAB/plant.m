function [v,i,p,bus,pout,d] = plant(g,sw)
% Fixed-step discrete PV, input capacitor and boost feeding a stiff DC bus.
persistent V I D count accum previous direction residual width
if isempty(V)
    V=98; I=8; D=.484; count=0; accum=0; previous=0; residual=0; width=0; direction=1;
end
dt=1e-6;
bus=190;
v=V;
i=I;
ipv=max(0,10.5*g-10.5*(max(0,V)/120)^18);
p=V*ipv;
d=D;
off=1-D;
if sw>0
    if mod(count,20)==0
        target=D*20+residual;
        width=round(target);
        residual=target-width;
    end
    off=double(mod(count,20)>=width);
end
oldI=I;
V=max(0,V+dt*(ipv-I)/470e-6);
I=max(0,I+dt*(V-.09*I-off*(bus+.85)-.05*(1-off)*I)/.001);
pout=bus*(I+oldI)*0.5*off;
accum=accum+p;
count=count+1;
if count>=20000
    if accum<previous
        direction=-direction;
    end
    previous=accum;
    accum=0; count=0;
    D=min(.70,max(.30,D+.005*direction));
end
end
