local lc_NodeStateBase = {}

function lc_NodeStateBase:OnConstruct(WidgetIndex, NodeCfg, PositionX, PositionY, SizeX, SizeY)
  self.WidgetType = NodeCfg.NodeType
  self.WidgetIndex = WidgetIndex
  self.WidgetBP = nil
  self.NodeName = NodeCfg.NodeName
  self.VerticalAlignment = NodeCfg.Alignment
  self.Size = UE.FVector2D(SizeX, SizeY)
  self.PreDot = nil
  self.PostDot = nil
  self.Row = NodeCfg.Row
  self.Column = NodeCfg.Column
  self.PositionX = PositionX
  self.PositionY = PositionY
  self.Unlocked = false
  self.DelegateParam = nil
  self.PreDotIndex = nil
  self.PostDotIndex = nil
  self.ButtonCPPDelegateBindMap = {}
  self._BoardCppClickBindId = nil
  self._BoardGamepadClickedBindId = nil
  self._BoardGamepadHoveredBindId = nil
  self.ClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.HoveredDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.UnHoveredDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PressedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ReleasedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GamePadClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GamePadHoveredDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWidgetShow = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWidgetHide = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._BoardPresentationOnShowBindId = nil
end

function lc_NodeStateBase:Height()
  return self.Size.Y
end

function lc_NodeStateBase:Width()
  return self.Size.X
end

function lc_NodeStateBase:GetLeftCenter()
  return self.PositionX, self.PositionY
end

function lc_NodeStateBase:GetRightCenter()
  return self.PositionX + self:Width(), self.PositionY
end

function lc_NodeStateBase:GetFocusCenterX()
  return self.PositionX + self:Width() * 0.5
end

function lc_NodeStateBase:OnShown(WidgetBP, WidgetIndex)
  if WidgetIndex ~= self.WidgetIndex then
    return
  end
  self.WidgetBP = WidgetBP
  self.OnWidgetShow:Broadcast(WidgetBP)
  if WidgetBP and WidgetBP.Select_Reset then
    _SP.Logger.LogFormat("[CBN_COMMONIN] lc_NodeStateBase.OnShown node=%s widgetIdx=%d play Common_In (Select_Reset)", tostring(self.NodeName or self.WidgetIndex), WidgetIndex)
    WidgetBP:PlayAnimation(WidgetBP.Select_Reset)
    WidgetBP:PlayAnimation(WidgetBP.Common_In)
  end
end

function lc_NodeStateBase:BindDelegates(WidgetBP)
  if nil == WidgetBP or nil == WidgetBP.Btn_ClickArea_Gamepad then
    return
  end
  local t_insert = table.insert
  t_insert(self.ButtonCPPDelegateBindMap, _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea_Gamepad.OnClicked, self, self.On_GamePadClicked))
  t_insert(self.ButtonCPPDelegateBindMap, _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea_Gamepad.OnHovered, self, self.On_GamePadHovered))
  t_insert(self.ButtonCPPDelegateBindMap, _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnClicked, self, self.On_Clicked))
  t_insert(self.ButtonCPPDelegateBindMap, _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnHovered, self, self.On_Hovered))
  t_insert(self.ButtonCPPDelegateBindMap, _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnUnhovered, self, self.On_UnHovered))
  t_insert(self.ButtonCPPDelegateBindMap, _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnPressed, self, self.On_Pressed))
  t_insert(self.ButtonCPPDelegateBindMap, _SP.DelegateEntry:RegisterMulticastCPPDelegate(WidgetBP.Btn_ClickArea.OnReleased, self, self.On_Released))
end

function lc_NodeStateBase:UnBindDelegates()
  for _, BindID in ipairs(self.ButtonCPPDelegateBindMap) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.ButtonCPPDelegateBindMap = {}
end

function lc_NodeStateBase:SetUnlocked(Unlocked, DelegateParam)
  self.Unlocked = Unlocked
  self.DelegateParam = DelegateParam
  if self.WidgetBP then
  end
end

function lc_NodeStateBase:OnDotShown(WidgetBP, WidgetIndex)
  if WidgetIndex == self.PreDotIndex then
    self.PreDot = WidgetBP
  elseif WidgetIndex == self.PostDotIndex then
    self.PostDot = WidgetBP
  end
end

function lc_NodeStateBase:OnDotHidden(WidgetIndex)
  if WidgetIndex == self.PreDotIndex then
    self.PreDot = nil
  elseif WidgetIndex == self.PostDotIndex then
    self.PostDot = nil
  end
end

function lc_NodeStateBase:SyncCreatePreDot(WidgetIndex)
  self.PreDotIndex = WidgetIndex
end

function lc_NodeStateBase:SyncCreatePostDot(WidgetIndex)
  self.PostDotIndex = WidgetIndex
end

function lc_NodeStateBase:GetPreDot()
  return self.PreDot
end

function lc_NodeStateBase:GetPostDot()
  return self.PostDot
end

function lc_NodeStateBase:OnHidden(WidgetIndex)
  if WidgetIndex ~= self.WidgetIndex then
    return
  end
  local hiddenBp = self.WidgetBP
  self.WidgetBP = nil
  self:UnbindBoardNodePresentationBinds()
  self:UnBindDelegates()
  self.OnWidgetHide:Broadcast(hiddenBp)
end

function lc_NodeStateBase:UnbindBoardCppClickIfAny()
  if self._BoardCppClickBindId then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._BoardCppClickBindId)
    self._BoardCppClickBindId = nil
  end
end

function lc_NodeStateBase:UnbindBoardGamepadBindsIfAny()
  if self._BoardGamepadClickedBindId then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._BoardGamepadClickedBindId)
    self._BoardGamepadClickedBindId = nil
  end
  if self._BoardGamepadHoveredBindId then
    _SP.DelegateEntry:UnRegisterCppDelegate(self._BoardGamepadHoveredBindId)
    self._BoardGamepadHoveredBindId = nil
  end
end

function lc_NodeStateBase:UnbindBoardNodePresentationBinds()
  self:UnbindBoardCppClickIfAny()
  self:UnbindBoardGamepadBindsIfAny()
end

function lc_NodeStateBase:On_Clicked(DelegateID)
  self.ClickedDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeStateBase:On_Hovered(DelegateID)
  self.HoveredDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeStateBase:On_UnHovered(DelegateID)
  self.UnHoveredDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeStateBase:On_Pressed(DelegateID)
  self.PressedDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeStateBase:On_Released(DelegateID)
  self.ReleasedDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeStateBase:On_GamePadClicked(DelegateID)
  self.GamePadClickedDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeStateBase:On_GamePadHovered(DelegateID)
  self.GamePadHoveredDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeStateBase:BindClickedDelegate(luaobject, callback, ...)
  return self.ClickedDelegate:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:UnBindClickedDelegate(bind_id)
  self.ClickedDelegate:UnRegister(bind_id)
end

function lc_NodeStateBase:BindHoveredDelegate(luaobject, callback, ...)
  return self.HoveredDelegate:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:UnBindHoveredDelegate(bind_id)
  self.HoveredDelegate:UnRegister(bind_id)
end

function lc_NodeStateBase:BindUnHoveredDelegate(luaobject, callback, ...)
  return self.UnHoveredDelegate:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:UnBindUnHoveredDelegate(bind_id)
  self.UnHoveredDelegate:UnRegister(bind_id)
end

function lc_NodeStateBase:BindPressedDelegate(luaobject, callback, ...)
  return self.PressedDelegate:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:UnBindPressedDelegate(bind_id)
  self.PressedDelegate:UnRegister(bind_id)
end

function lc_NodeStateBase:BindReleasedDelegate(luaobject, callback, ...)
  return self.ReleasedDelegate:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:UnBindReleasedDelegate(bind_id)
  self.ReleasedDelegate:UnRegister(bind_id)
end

function lc_NodeStateBase:BindGamePadClickedDelegate(luaobject, callback, ...)
  return self.GamePadClickedDelegate:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:UnBindGamePadClickedDelegate(bind_id)
  self.GamePadClickedDelegate:UnRegister(bind_id)
end

function lc_NodeStateBase:BindGamePadHoveredDelegate(luaobject, callback, ...)
  return self.GamePadHoveredDelegate:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:UnBindGamePadHoveredDelegate(bind_id)
  self.GamePadHoveredDelegate:UnRegister(bind_id)
end

function lc_NodeStateBase:BindOnWidgetShowDelegate(luaobject, callback, ...)
  return self.OnWidgetShow:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:ReplaceBoardPresentationOnWidgetShowBind(luaobject, callback, ...)
  if self._BoardPresentationOnShowBindId then
    self:UnBindOnWidgetShowDelegate(self._BoardPresentationOnShowBindId)
    self._BoardPresentationOnShowBindId = nil
  end
  self._BoardPresentationOnShowBindId = self:BindOnWidgetShowDelegate(luaobject, callback, ...)
  return self._BoardPresentationOnShowBindId
end

function lc_NodeStateBase:ClearBoardPresentationOnWidgetShowBind()
  if self._BoardPresentationOnShowBindId then
    self:UnBindOnWidgetShowDelegate(self._BoardPresentationOnShowBindId)
    self._BoardPresentationOnShowBindId = nil
  end
end

function lc_NodeStateBase:UnBindOnWidgetShowDelegate(bind_id)
  self.OnWidgetShow:UnRegister(bind_id)
end

function lc_NodeStateBase:BindOnWidgetHideDelegate(luaobject, callback, ...)
  return self.OnWidgetHide:Register(luaobject, callback, ...)
end

function lc_NodeStateBase:UnBindOnWidgetHideDelegate(bind_id)
  self.OnWidgetHide:UnRegister(bind_id)
end

return lc_NodeStateBase
