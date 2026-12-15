local c_UMG_NavigationTrack_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NavigationTrack_Base:OnPreInitialize(InNavType, InPointID, InNavWidgetHandleID, InFunctionConsumerType, InConsumerID, InSocketName)
  self.bNeedPlayCommonOutAnimation = false
  self.NavType = InNavType
  self.PointID = InPointID
  self.WidgetControllerID = InNavWidgetHandleID
  if self.WidgetBP and InNavWidgetHandleID and InConsumerID and InFunctionConsumerType then
    local SocketName = InSocketName or ""
    self.InConsumerID = InConsumerID
    self.InFunctionConsumerType = InFunctionConsumerType
    self.WidgetBP:SetTrackToActor(InNavWidgetHandleID, InFunctionConsumerType, InConsumerID, SocketName)
  end
end

function c_UMG_NavigationTrack_Base:OnInitialize()
  self.NavType = -1
  self.PointID = -1
  self.WidgetControllerID = -1
  self.InConsumerID = -1
  self.InFunctionConsumerType = -1
  self.accumDeltaTime = 0.0
end

function c_UMG_NavigationTrack_Base:RegisterTick()
  self.UISystem = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  if self.UISystem then
    self.TickHandle = self.UISystem:RegisterTick(self)
  end
end

function c_UMG_NavigationTrack_Base:UnRegisterTick()
  self.UISystem = self.ParentSubModule:GetSubModuleSystem("NavigationUISystem")
  if self.TickHandle and self.UISystem then
    self.UISystem:UnRegisterTick(self.TickHandle)
    self.TickHandle = nil
  end
end

function c_UMG_NavigationTrack_Base:OnTick_Base(DeltaTime)
  self:OnTick(DeltaTime)
end

function c_UMG_NavigationTrack_Base:OnTick(DeltaTime)
end

function c_UMG_NavigationTrack_Base:OnUnInitialize()
  self:UnRegisterTick()
end

function c_UMG_NavigationTrack_Base:OnShow()
end

function c_UMG_NavigationTrack_Base:OnHidden()
end

return c_UMG_NavigationTrack_Base
