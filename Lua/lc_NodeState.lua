local lc_NodeState = {}

function lc_NodeState:OnConstruct(WidgetIndex, NodeCfg, PositionX, PositionY, SizeX, SizeY)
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
  self.ClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.HoveredDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.UnHoveredDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PressedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ReleasedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GamePadClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.GamePadHoveredDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWidgetShow = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnWidgetHide = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function lc_NodeState:Height()
  return self.Size.Y
end

function lc_NodeState:Width()
  return self.Size.X
end

function lc_NodeState:GetLeftCenter()
  return self.PositionX, self.PositionY
end

function lc_NodeState:GetRightCenter()
  return self.PositionX + self:Width(), self.PositionY
end

function lc_NodeState:OnShown(WidgetBP, WidgetIndex)
  if WidgetIndex ~= self.WidgetIndex then
    return
  end
  self.WidgetBP = WidgetBP
  self.OnWidgetShow:Broadcast(WidgetBP)
end

function lc_NodeState:BindDelegates(WidgetBP)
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

function lc_NodeState:UnBindDelegates()
  for _, BindID in ipairs(self.ButtonCPPDelegateBindMap) do
    _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
  end
  self.ButtonCPPDelegateBindMap = {}
end

function lc_NodeState:SetUnlocked(Unlocked, DelegateParam)
  self.Unlocked = Unlocked
  self.DelegateParam = DelegateParam
  if self.WidgetBP then
  end
end

function lc_NodeState:OnDotShown(WidgetBP, WidgetIndex)
  if WidgetIndex == self.PreDotIndex then
    self.PreDot = WidgetBP
  elseif WidgetIndex == self.PostDotIndex then
    self.PostDot = WidgetBP
  end
end

function lc_NodeState:OnDotHidden(WidgetIndex)
  if WidgetIndex == self.PreDotIndex then
    self.PreDot = nil
  elseif WidgetIndex == self.PostDotIndex then
    self.PostDot = nil
  end
end

function lc_NodeState:SyncCreatePreDot(WidgetIndex)
  self.PreDotIndex = WidgetIndex
end

function lc_NodeState:SyncCreatePostDot(WidgetIndex)
  self.PostDotIndex = WidgetIndex
end

function lc_NodeState:GetPreDot()
  return self.PreDot
end

function lc_NodeState:GetPostDot()
  return self.PostDot
end

function lc_NodeState:OnHidden(WidgetIndex)
  if WidgetIndex ~= self.WidgetIndex then
    return
  end
  local hiddenBp = self.WidgetBP
  self.WidgetBP = nil
  self:UnBindDelegates()
  self.OnWidgetHide:Broadcast(hiddenBp)
end

function lc_NodeState:On_Clicked(DelegateID)
  self.ClickedDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeState:On_Hovered(DelegateID)
  self.HoveredDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeState:On_UnHovered(DelegateID)
  self.UnHoveredDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeState:On_Pressed(DelegateID)
  self.PressedDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeState:On_Released(DelegateID)
  self.ReleasedDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeState:On_GamePadClicked(DelegateID)
  self.GamePadClickedDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeState:On_GamePadHovered(DelegateID)
  self.GamePadHoveredDelegate:Broadcast(DelegateID, self.WidgetBP, self.DelegateParam)
end

function lc_NodeState:BindClickedDelegate(luaobject, callback, ...)
  return self.ClickedDelegate:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindClickedDelegate(bind_id)
  self.ClickedDelegate:UnRegister(bind_id)
end

function lc_NodeState:BindHoveredDelegate(luaobject, callback, ...)
  return self.HoveredDelegate:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindHoveredDelegate(bind_id)
  self.HoveredDelegate:UnRegister(bind_id)
end

function lc_NodeState:BindUnHoveredDelegate(luaobject, callback, ...)
  return self.UnHoveredDelegate:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindUnHoveredDelegate(bind_id)
  self.UnHoveredDelegate:UnRegister(bind_id)
end

function lc_NodeState:BindPressedDelegate(luaobject, callback, ...)
  return self.PressedDelegate:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindPressedDelegate(bind_id)
  self.PressedDelegate:UnRegister(bind_id)
end

function lc_NodeState:BindReleasedDelegate(luaobject, callback, ...)
  return self.ReleasedDelegate:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindReleasedDelegate(bind_id)
  self.ReleasedDelegate:UnRegister(bind_id)
end

function lc_NodeState:BindGamePadClickedDelegate(luaobject, callback, ...)
  return self.GamePadClickedDelegate:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindGamePadClickedDelegate(bind_id)
  self.GamePadClickedDelegate:UnRegister(bind_id)
end

function lc_NodeState:BindGamePadHoveredDelegate(luaobject, callback, ...)
  return self.GamePadHoveredDelegate:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindGamePadHoveredDelegate(bind_id)
  self.GamePadHoveredDelegate:UnRegister(bind_id)
end

function lc_NodeState:BindOnWidgetShowDelegate(luaobject, callback, ...)
  return self.OnWidgetShow:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindOnWidgetShowDelegate(bind_id)
  self.OnWidgetShow:UnRegister(bind_id)
end

function lc_NodeState:BindOnWidgetHideDelegate(luaobject, callback, ...)
  return self.OnWidgetHide:Register(luaobject, callback, ...)
end

function lc_NodeState:UnBindOnWidgetHideDelegate(bind_id)
  self.OnWidgetHide:UnRegister(bind_id)
end

return lc_NodeState
