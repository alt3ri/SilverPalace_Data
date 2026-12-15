local c_UMG_Common_Tab_Primary_PC = _SP.MakeClass("Global/GlobalSystem/UIManager/SubDynamicController/Controller/CommonTab/c_UMG_Common_Tab_Primary_Base")

function c_UMG_Common_Tab_Primary_PC:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  c_UMG_Common_Tab_Primary_PC.Super.OnInitialize(self)
  self.ShortcutKeyEnable = true
end

function c_UMG_Common_Tab_Primary_PC:OnUnInitialize()
  c_UMG_Common_Tab_Primary_PC.Super.OnUnInitialize(self)
  self.ShortcutKeyEnable = true
end

function c_UMG_Common_Tab_Primary_PC:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if not self.ShortcutKeyEnable then
    return false
  end
  local InputLogicKeyEnum = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  if UIInputEvent.InputLogicKey == InputLogicKeyEnum.LK_Key_Q then
    self:SelectTabByIndex(self.SelectIndex - 1, true)
    return true
  elseif UIInputEvent.InputLogicKey == InputLogicKeyEnum.LK_Key_E then
    self:SelectTabByIndex(self.SelectIndex + 1, true)
    return true
  end
  return false
end

function c_UMG_Common_Tab_Primary_PC:SetShortcutKeyEnable(bEnable)
  self.ShortcutKeyEnable = bEnable
end

return c_UMG_Common_Tab_Primary_PC
