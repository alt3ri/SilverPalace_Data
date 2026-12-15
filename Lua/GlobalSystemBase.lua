local GlobalSystemBase = {}

function GlobalSystemBase:OnInitialize()
  _SP.Logger.LogWarn("GlobalSystemBase:OnInitialize Need to be override")
end

function GlobalSystemBase:OnUnInitialize()
  _SP.Logger.LogWarn("GlobalSystemBase:OnUnInitialize Need to be override")
end

function GlobalSystemBase:OnPostInitialize()
end

function GlobalSystemBase:StartAsyncLoadAsset_GlobalSystemBase(SystemWaitingList, key)
  local mClass = self.Super
  local selfFun = rawget(mClass, "StartAsyncLoadAsset")
  if nil ~= selfFun then
    _SP.Logger.Log("GlobalSystemBase:StartAsyncLoadAsset_GlobalSystemBase StartAsyncLoadAsset System : " .. tostring(key))
    self.AsyncLoadHandle_GlobalSystemBase = SystemWaitingList:RegisterWaitingList(key)
    self:StartAsyncLoadAsset()
  else
    _SP.Logger.Log("GlobalSystemBase:StartAsyncLoadAsset have not be override will not start load , system key : " .. tostring(key))
  end
end

function GlobalSystemBase:OnAsyncLoadOver()
  if self.AsyncLoadHandle_GlobalSystemBase ~= nil then
    self.AsyncLoadHandle_GlobalSystemBase:OnWaitingOver()
  else
    _SP.Logger.LogWarn("GlobalSystemBase:OnAsyncLoadOver AsyncLoadHandle_GlobalSystemBase is nil ")
  end
end

function GlobalSystemBase:StartAsyncLoadAsset()
end

return GlobalSystemBase
