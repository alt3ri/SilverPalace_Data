local c_UMG_SmallMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SmallMap:OnInitialize()
  self.enterWorldStateBindId = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
end

function c_UMG_SmallMap:OnShow()
end

function c_UMG_SmallMap:OnEnterWorldState(fromState, toState)
  if toState.EWS == UE.EWorldState.EWS_LittleGame then
    self.ViewModel:CloseWidget(self.WidgetName)
  elseif toState.EWS == UE.EWorldState.EWS_Dialogue then
    self.ViewModel:CloseWidget(self.WidgetName)
  else
    self.ViewModel:OpenWidget(self.WidgetName)
  end
end

function c_UMG_SmallMap:SmallMapUpdate(Position, Yaw, RoleY)
  self.WidgetBP:UpdatePosition(Position)
  self.WidgetBP:UpdateYaw(Yaw)
  self.WidgetBP:UpdateRoleYaw(RoleY)
end

function c_UMG_SmallMap:OnHidden()
end

function c_UMG_SmallMap:OnUnInitialize()
end

return c_UMG_SmallMap
