%%
%JSON Message Function
function WaitProcDisplay(modelCommID)
    TimeMsg(modelCommID);
    
    modelMsg = pnet(modelCommID, 'read', 'noblock');
    while(isempty(strfind(modelMsg, 'set-mp-time')))
       if(~isempty(modelMsg))
        SyncMsg(modelCommID);
       end
       modelMsg = pnet(modelCommID, 'read', 'noblock');
    end
    
    SyncMsg(modelCommID);
    startTime = ConvertJSONTime(modelMsg);
    disp('Wait!');
    WaitJSON(modelCommID, modelMsg, startTime, 0.008);
end