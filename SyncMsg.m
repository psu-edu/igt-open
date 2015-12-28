%%JSON Message Function
function SyncMsg(modelCommID)
    pnet(modelCommID, 'write', sprintf(char(strcat('{"model":"IGT",',...
                        '"method":"sync","params":{}}\n'))));
end

