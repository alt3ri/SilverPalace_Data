local s_CSM_BDUI_BattleEventDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_BDUI_BattleEventDispatcher:OnConstruct(waitingList)
end

function s_CSM_BDUI_BattleEventDispatcher:OnInitialize(waitingList)
  self.UIControllerSubModule = self:GetOtherSubModule("CommonUISubModule")
  if not self.UIControllerSubModule then
    _SP.Logger.LogWarn("s_CSM_BDUI_LockWidgetSystem: UIControllerSubModule is nil")
  else
    self.Bind_OnMainUIActive = self.UIControllerSubModule.Delegate_OnMainUIActive:Register(self, self.ShowFoolProofPopWidget)
    self.Bind_OnMainUIDeActive = self.UIControllerSubModule.Delegate_OnMainUIDeActive:Register(self, self.HideFoolProofPopWidget)
  end
end

function s_CSM_BDUI_BattleEventDispatcher:HideFoolProofPopWidget()
  local FoolProof_Pop = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_FoolProof_Pop")
  if FoolProof_Pop then
    FoolProof_Pop:OnPause()
  end
end

function s_CSM_BDUI_BattleEventDispatcher:ShowFoolProofPopWidget()
  local FoolProof_Pop = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_FoolProof_Pop")
  if FoolProof_Pop then
    FoolProof_Pop:OnResume()
  end
end

function s_CSM_BDUI_BattleEventDispatcher:OnUnInitialize()
  if self.UIControllerSubModule then
    self.UIControllerSubModule.Delegate_OnMainUIActive:UnRegister(self.Bind_OnMainUIActive)
    self.UIControllerSubModule.Delegate_OnMainUIDeActive:UnRegister(self.Bind_OnMainUIDeActive)
  end
end

function s_CSM_BDUI_BattleEventDispatcher:ShowAutoDifficultyDialogue(LuaObject, confirmCallBack, cancelCallBack, closeCallBack)
  local WidgetLuaObject = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_BattleDynamicUI_PopupConfirm")
  local args = {}
  args.confirmCallBack = confirmCallBack
  args.closeCallBack = closeCallBack
  args.cancelCallBack = cancelCallBack
  args.luaObject = LuaObject
  args.title = 1010300284
  args.content = 1010300285
  args.confirmText = 1010300251
  args.cancelText = 1010300252
  WidgetLuaObject:Init(args)
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_BattleDynamicUI_PopupConfirm")
end

function s_CSM_BDUI_BattleEventDispatcher:ShowAttackTipDialogue(LuaObject, confirmCallBack, cancelCallBack, closeCallBack)
  local WidgetLuaObject = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_BattleDynamicUI_PopupConfirm")
  local args = {}
  args.confirmCallBack = confirmCallBack
  args.closeCallBack = closeCallBack
  args.cancelCallBack = cancelCallBack
  args.luaObject = LuaObject
  args.title = 1010300294
  args.content = 1010300292
  args.confirmText = 1010300251
  args.cancelText = 1010300252
  WidgetLuaObject:Init(args)
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_BattleDynamicUI_PopupConfirm")
end

function s_CSM_BDUI_BattleEventDispatcher:ShowDifficultyDowngradeDialogue(LuaObject, confirmCallBack, cancelCallBack, closeCallBack)
  local WidgetLuaObject = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_BattleDynamicUI_PopupConfirm")
  local args = {}
  args.confirmCallBack = confirmCallBack
  args.closeCallBack = closeCallBack
  args.cancelCallBack = cancelCallBack
  args.luaObject = LuaObject
  args.title = 1010300315
  args.content = 1010300292
  args.confirmText = 1010300251
  args.cancelText = 1010300252
  WidgetLuaObject:Init(args)
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_BattleDynamicUI_PopupConfirm")
end

function s_CSM_BDUI_BattleEventDispatcher:ShowDifficultyUpgradeDialogue(LuaObject, confirmCallBack, cancelCallBack, closeCallBack)
  local WidgetLuaObject = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_BattleDynamicUI_PopupConfirm")
  local args = {}
  args.confirmCallBack = confirmCallBack
  args.closeCallBack = closeCallBack
  args.cancelCallBack = cancelCallBack
  args.luaObject = LuaObject
  args.title = 1010300315
  args.content = 1010300311
  args.confirmText = 1010300251
  args.cancelText = 1010300252
  WidgetLuaObject:Init(args)
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_BattleDynamicUI_PopupConfirm")
end

function s_CSM_BDUI_BattleEventDispatcher:ShowDifficultySelectDialogue(LuaObject, selectedIndex, confirmCallBack, cancelCallBack, closeCallBack)
  local WidgetLuaObject = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_BattleDynamicUI_PopupDifficultySelect")
  local args = {}
  args.confirmCallBack = confirmCallBack
  args.closeCallBack = closeCallBack
  args.cancelCallBack = cancelCallBack
  args.luaObject = LuaObject
  args.selectedIndex = selectedIndex
  WidgetLuaObject:Init(args)
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_BattleDynamicUI_PopupDifficultySelect")
end

function s_CSM_BDUI_BattleEventDispatcher:ShowBattleTips(Param)
  local FoolProof_Pop = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_FoolProof_Pop")
  _SP.Logger:Log("s_CSM_BDUI_BattleEventDispatcher:ShowBattleTips \229\176\157\232\175\149\230\152\190\231\164\186\230\143\144\231\164\186" .. tostring(Param))
  if FoolProof_Pop then
    FoolProof_Pop:SetShowType(Param)
  end
end

function s_CSM_BDUI_BattleEventDispatcher:OnInitializeNetworkData(waitingList)
end

function s_CSM_BDUI_BattleEventDispatcher:OnActive()
end

function s_CSM_BDUI_BattleEventDispatcher:OnClear(waitingList)
end

return s_CSM_BDUI_BattleEventDispatcher
