local IsForced = require("Module.CommonSubModule.SubModule_Guide.GuideStepObjects.s_CSM_G_GuideGroup").IsForced
local SM_BW_POITask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_POITask.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_POITask/SMC_BW_POITask"):New()
SM_BW_POITask.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_POITask/SL_BW_POITask"):New()

function SM_BW_POITask:OnConstruct(MainModuleConfig)
end

function SM_BW_POITask:OnInitialize(MainModuleConfig)
end

function SM_BW_POITask:OnUnInitialize()
end

function SM_BW_POITask:RegisterPOITaskActiveDelegate(LuaObject, Callback, ...)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  return POITaskSys:RegisterPOITaskActiveDelegate(LuaObject, Callback, ...)
end

function SM_BW_POITask:UnRegisterPOITaskActiveDelegate(BindId)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  POITaskSys:UnRegisterPOITaskActiveDelegate(BindId)
end

function SM_BW_POITask:RemovePOITaskNavigationPoint(TaskID)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  POITaskSys:RemovePOITaskNavigationPoint(TaskID)
end

function SM_BW_POITask:AddPOITaskNavigationPoint(TaskID)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  POITaskSys:AddPOITaskNavigationPoint(TaskID)
end

function SM_BW_POITask:ActivePOITask(POITaskID, bActive)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  POITaskSys:OnActivePOITask(POITaskID, bActive)
end

function SM_BW_POITask:GetCurActivePOITaskID()
  local POITaskSys = self:GetSubModuleSystem("POITask")
  return POITaskSys:GetCurActivePOITaskID()
end

function SM_BW_POITask:IsPOITaskTriggered(TaskID)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  return POITaskSys:IsPOITaskTriggered(TaskID)
end

function SM_BW_POITask:GetCurTrackTaskID()
  local POITaskSys = self:GetSubModuleSystem("POITask")
  return POITaskSys:GetTrackTaskID()
end

function SM_BW_POITask:NeedAutoTickSystem()
  return true
end

function SM_BW_POITask:RegisterPOITaskStateChangeDelegate(LuaObject, Callback, ...)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  return POITaskSys:RegisterPOITaskStateChangeDelegate(LuaObject, Callback, ...)
end

function SM_BW_POITask:UnRegisterPOITaskStateChangeDelegate(BindId)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  POITaskSys:UnRegisterPOITaskStateChangeDelegate(BindId)
end

function SM_BW_POITask:GetPoiTaskTriggerInfo(TaskID)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  return POITaskSys:GetPoiTaskTriggerInfo(TaskID)
end

function SM_BW_POITask:Debug_POITaskPopupAnimation(TaskID)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  if POITaskSys then
    POITaskSys:PlayPOITaskPopup(TaskID)
  end
end

function SM_BW_POITask:RegisterPOITaskStreetPhotoDeactiveDelegate(LuaObject, Callback, ...)
  local StreetSys = self:GetSubModuleSystem("POITaskStreet")
  if not StreetSys then
    return nil
  end
  return StreetSys:RegisterPOITaskStreetPhotoDeactiveDelegate(LuaObject, Callback, ...)
end

function SM_BW_POITask:UnRegisterPOITaskStreetPhotoDeactiveDelegate(BindId)
  local StreetSys = self:GetSubModuleSystem("POITaskStreet")
  if not StreetSys then
    return
  end
  StreetSys:UnRegisterPOITaskStreetPhotoDeactiveDelegate(BindId)
end

function SM_BW_POITask:OpenStreetSystemGroup(photoImg)
  local StreetSys = self:GetSubModuleSystem("POITaskStreet")
  if not StreetSys then
    return
  end
  StreetSys:OpenStreetPhotoGroup(photoImg, true)
end

function SM_BW_POITask:IsTaskInQuestionMarkState(TaskID)
  local POITaskSys = self:GetSubModuleSystem("POITask")
  if not POITaskSys then
    return false
  end
  return POITaskSys:IsTaskInQuestionMarkState(TaskID)
end

function SM_BW_POITask:OpenStreetHUDGroup(photoImg)
  local POITaskSys = self:GetSubModuleSystem("POITaskStreet")
  if not POITaskSys then
    return
  end
  POITaskSys:OpenStreetHUDGroup(photoImg)
end

function SM_BW_POITask:IsStreetPhotoActive(photoImg)
  local POSys = self:GetSubModuleSystem("POITaskStreet")
  if not POSys then
    return false
  end
  return POSys:IsStreetPhotoActive(photoImg)
end

return SM_BW_POITask
