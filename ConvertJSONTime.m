%%
%JSON Message Function
function timeNum = ConvertJSONTime(modelMsg)
    timeLoc = strfind(modelMsg, '"time":') + 7;
    endDQLoc = strfind(modelMsg(timeLoc: end), '},');
    timeNum = modelMsg(timeLoc:(timeLoc+endDQLoc(1)-2));
    timeNum = str2double(timeNum);
end