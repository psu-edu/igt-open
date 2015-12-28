%Function used to collect data during the intertrial break
function InterTrialDataCollect(serialFile, myPort, maxComponents, tStart)
    if( myPort == -1 || myPort )
        return;
    end
    WaitSecs(0.025);
    [pktData, tReceived] = IOPort('Read', myPort, 1, maxComponents);
    if( pktData(1) == 68 && pktData(2) == 68 )
        fprintf(serialFile, '\n');
        fprintf(serialFile, '%f\t', (tReceived - tStart));
        fprintf(serialFile, '%d\t', pktData);
        %countBytes = 1;
    elseif( pktData(2) == 68 )
        fprintf(serialFile, '%d\t', pktData(1));
        fprintf(serialFile, '\n');
        fprintf(serialFile, '%f\t', (tReceived - tStart));
        fprintf(serialFile, '%d\t', pktData(2:end));
        %countBytes = 1;
    elseif( pktData(1) == 68 )
        fprintf(serialFile, '%d\t', pktData);
    else
        fprintf(serialFile, '%d\t', pktData);
        %countBytes = countBytes + 1;
    end
end

