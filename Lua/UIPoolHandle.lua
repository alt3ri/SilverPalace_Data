local UIPoolHandle = {}

local function StopWidgetAnimations(widget)
  if widget and widget.StopAllAnimations then
    widget:StopAllAnimations()
  end
end

function UIPoolHandle:GetAllWidgetInfo()
  local InfoList = {}
  for key, WidgetID in pairs(self.HandleInfo.WidgetIDList) do
    local Info = {}
    Info.WidgetID = WidgetID
    Info.Widget = self:GetWidgetByWidgetID(WidgetID)
    InfoList[#InfoList + 1] = Info
  end
  return InfoList
end

function UIPoolHandle:GetAllExpansionWidgetInfo()
  local InfoList = {}
  for key, WidgetID in pairs(self.HandleInfo.ExpansionWidgetIDList) do
    local Info = {}
    Info.WidgetID = WidgetID
    Info.Widget = self:GetWidgetByWidgetID(WidgetID)
    InfoList[#InfoList + 1] = Info
  end
  return InfoList
end

function UIPoolHandle:ReleaseAll()
  if not self.HandleInfo or not self.HandleInfo.WidgetIDList then
    return
  end
  local luaArray = _SP.BaseType.TArray:new()
  for key, WidgetID in pairs(self.HandleInfo.WidgetIDList) do
    StopWidgetAnimations(self:GetWidgetByWidgetID(WidgetID))
    luaArray:Add(WidgetID)
  end
  self.WidgetPoolManager:ReleaseByDelegateID(self.HandleInfo.DelegateID, _SP.TypeConversion.toUETArray(luaArray, _SP.TypeConversion.CppBaseType.int))
  _SP.UIManager:ClearHandle(self.HandleInfo.DelegateID)
end

function UIPoolHandle:ReleaseByWidgetID(WidgetID)
  local luaArray = _SP.BaseType.TArray:new()
  StopWidgetAnimations(self:GetWidgetByWidgetID(WidgetID))
  luaArray:Add(WidgetID)
  self.WidgetPoolManager:ReleaseByDelegateID(self.HandleInfo.DelegateID, _SP.TypeConversion.toUETArray(luaArray, _SP.TypeConversion.CppBaseType.int))
  self:UpdateWidgetIDList()
  if 0 == #self.HandleInfo.WidgetIDList then
    _SP.UIManager:ClearHandle(self.HandleInfo.DelegateID)
  end
end

function UIPoolHandle:GetWidgetByWidgetID(WidgetID)
  return self.WidgetPoolManager:GetWidgetByWidgetID(WidgetID)
end

function UIPoolHandle:GetWidgetIDtList()
  return self.HandleInfo.WidgetIDList
end

function UIPoolHandle:GetExpansionWidgetIDList()
  return self.HandleInfo.ExpansionWidgetIDList
end

function UIPoolHandle:OnConstruct(assetPath, initNum, delegateID)
  self.CPPUIManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameUIManager.StaticClass())
  if not self.CPPUIManager then
    _SP.Logger.LogWarn(string.format("UIManager:Initialize CPPUIManager Is Nil"))
    return
  end
  self.WidgetPoolManager = self.CPPUIManager.WidgetPoolManager
  self:InitUIPoolRecordInfo(assetPath, initNum, delegateID)
  _SP.Logger.LogFormat("UIPoolHandle:OnConstruct AssetPath : %s, InitNum : %d", assetPath, initNum)
end

function UIPoolHandle:OnDestroy()
  self.CPPUIManager = nil
  self.WidgetPoolManager = nil
  self.HandleInfo = {}
end

function UIPoolHandle:InitUIPoolRecordInfo(bpPath, initNum, delegateID)
  self.HandleInfo = {}
  self.HandleInfo.AssetPath = bpPath
  self.HandleInfo.DelegateID = delegateID
  self.HandleInfo.InitNum = initNum
  self.HandleInfo.TotalNum = initNum
  self.HandleInfo.ExpansionInfo = {}
  self.HandleInfo.ExpansionWidgetIDList = {}
  self.HandleInfo.WidgetIDList = {}
  self.HandleInfo.UseWidgetList = {}
  self.HandleInfo.FreeWidgetList = {}
  self.HandleInfo.bExpanding = false
  self.HandleInfo.bPoolExhausted = false
  self:UpdateWidgetIDList()
end

function UIPoolHandle:PickWidget()
  if not self.WidgetPoolManager then
    return
  end
  if 0 == #self.HandleInfo.FreeWidgetList then
    return
  end
  local WidgetID = table.remove(self.HandleInfo.FreeWidgetList)
  table.insert(self.HandleInfo.UseWidgetList, WidgetID)
  return self:GetWidgetByWidgetID(WidgetID)
end

function UIPoolHandle:PushWidget(widget)
  if not self.WidgetPoolManager then
    return
  end
  if 0 == _SP.SPUtil.CountTableNum(self.HandleInfo.UseWidgetList) then
    _SP.Logger.LogWarn("UIPoolHandle:PushWidget AssetPath : %s, DelegateID : %d, The Handle UseWidgetNum Is 0.", self.HandleInfo.AssetPath, self.HandleInfo.DelegateID)
    return
  end
  local WidgetID = self.WidgetPoolManager:GetWidgetIDByWidget(widget)
  if -1 == WidgetID then
    _SP.Logger.LogWarn("UIPoolHandle:PushWidget AssetPath : %s, DelegateID : %d, The WidgetID Is not Valid.", self.HandleInfo.AssetPath, self.HandleInfo.DelegateID)
    return
  end
  for Index, Value in pairs(self.HandleInfo.UseWidgetList) do
    if WidgetID == self.HandleInfo.UseWidgetList[Index] then
      self.HandleInfo.UseWidgetList[Index] = nil
    end
  end
  self.HandleInfo.FreeWidgetList[#self.HandleInfo.FreeWidgetList + 1] = WidgetID
  StopWidgetAnimations(widget)
  widget:RemoveFromParent()
end

function UIPoolHandle:ReleaseWidget()
  if not self.WidgetPoolManager then
    return
  end
  self:ReleaseAll()
end

function UIPoolHandle:ReleaseWidgetByPath()
  if not self.WidgetPoolManager then
    return
  end
  _SP.Logger.LogFormat("UIPoolHandle:ReleaseWidgetByPath AssetPath : %s", self.HandleInfo.AssetPath)
  self.WidgetPoolManager:ReleaseByPath(self.HandleInfo.AssetPath)
end

function UIPoolHandle:GetFreeWidgetNum()
  if not self.WidgetPoolManager then
    return 0
  end
  return #self.HandleInfo.FreeWidgetList
end

function UIPoolHandle:ExpansionHandle(count)
  if not self.WidgetPoolManager then
    return false
  end
  if self.HandleInfo.bExpanding then
    return true
  end
  count = math.floor(count)
  if count <= 0 then
    return false
  end
  if self.WidgetPoolManager.GetPathPoolRemaining ~= nil then
    local remaining = self.WidgetPoolManager:GetPathPoolRemaining(self.HandleInfo.AssetPath)
    if remaining <= 0 then
      if not self.HandleInfo.bPoolExhausted then
        _SP.Logger.LogWarn(string.format("UIPoolHandle:ExpansionHandle pool exhausted. AssetPath : %s, DelegateID : %d", self.HandleInfo.AssetPath, self.HandleInfo.DelegateID))
      end
      self.HandleInfo.bPoolExhausted = true
      return false
    end
    count = math.min(count, remaining)
  end
  local Created = self.WidgetPoolManager:ExpansionPoolWidget(count, self.HandleInfo.DelegateID, _SP.GetWorld())
  if type(Created) == "number" and Created <= 0 then
    self.HandleInfo.bExpanding = false
    self.HandleInfo.bPoolExhausted = true
    return false
  end
  local Granted = count
  if type(Created) == "number" then
    Granted = math.min(count, Created)
  end
  self.HandleInfo.bPoolExhausted = false
  self.HandleInfo.ExpansionInfo[#self.HandleInfo.ExpansionInfo + 1] = Granted
  self.HandleInfo.TotalNum = self.HandleInfo.TotalNum + Granted
  self.HandleInfo.bExpanding = true
  return true
end

function UIPoolHandle:OnExpansionFailed()
  if not self.HandleInfo then
    return
  end
  self.HandleInfo.bExpanding = false
  self.HandleInfo.bPoolExhausted = true
end

function UIPoolHandle:IsPoolExhausted()
  return self.HandleInfo ~= nil and self.HandleInfo.bPoolExhausted == true
end

function UIPoolHandle:BindExpansionCallBack(luaObject, callback)
  if not self.WidgetPoolManager then
    return
  end
  self.ExpansionCallBack = callback
  self.ExpansionLuaObject = luaObject
end

function UIPoolHandle:GetAssetPath()
  return self.HandleInfo.AssetPath
end

function UIPoolHandle:OnExpansionFinish()
  self.HandleInfo.bExpanding = false
  self:UpdateWidgetIDList()
  self:UpdateExpansionWidgetIDList()
  if self.ExpansionCallBack ~= nil then
    self.ExpansionCallBack(self.ExpansionLuaObject, self.HandleInfo.DelegateID)
  end
end

function UIPoolHandle:IsExpanding()
  return self.HandleInfo.bExpanding
end

function UIPoolHandle:UpdateWidgetIDList()
  self.HandleInfo.FreeWidgetList = {}
  self.HandleInfo.WidgetIDList = self.WidgetPoolManager:GetWidgetIDListByDelegateID(self.HandleInfo.DelegateID):ToTable()
  for index, widgetID in pairs(self.HandleInfo.WidgetIDList) do
    local bInUse = false
    for key, useWidgetID in pairs(self.HandleInfo.UseWidgetList) do
      if widgetID == useWidgetID then
        bInUse = true
      end
    end
    if not bInUse then
      self.HandleInfo.FreeWidgetList[#self.HandleInfo.FreeWidgetList + 1] = widgetID
    end
  end
end

function UIPoolHandle:UpdateExpansionWidgetIDList()
  self.HandleInfo.ExpansionWidgetIDList = self.WidgetPoolManager:GeExpansionWidgetIDListByDelegateID(self.HandleInfo.DelegateID):ToTable()
end

return UIPoolHandle
