local SM_Common_TextMask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TextMask.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TextMask/SMC_Common_TextMask"):New()
SM_Common_TextMask.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TextMask/SL_Common_TextMask"):New()

function SM_Common_TextMask:OnConstruct(MainModuleConfig)
  self.TextMaskSystem = self:GetSubModuleSystem("TextMask")
end

function SM_Common_TextMask:OnInitialize(MainModuleConfig)
end

function SM_Common_TextMask:OnUnInitialize()
  self.TextMaskSystem = nil
end

function SM_Common_TextMask:IsUnlockConditionReached(UnlockConditionID)
  return self.TextMaskSystem:IsUnlockConditionReached(UnlockConditionID)
end

function SM_Common_TextMask:ReqTextMaskReveal(MaskIDList)
  return self.TextMaskSystem:ReqTextMaskReveal(MaskIDList)
end

function SM_Common_TextMask:ReqTextMaskRevealedIDList()
  return self.TextMaskSystem:ReqTextMaskRevealedIDList()
end

function SM_Common_TextMask:RegisterTextMaskRevealedIDListQueryResult(LuaObject, Callback)
  return self.TextMaskSystem:RegisterTextMaskRevealedIDListQueryResult(LuaObject, Callback)
end

function SM_Common_TextMask:UnRegisterTextMaskRevealedIDListQueryResult(BindID)
  self.TextMaskSystem:UnRegisterTextMaskRevealedIDListQueryResult(BindID)
end

function SM_Common_TextMask:IsTextMaskUnlockConditionReached(MaskID)
  return self.TextMaskSystem:IsTextMaskUnlockConditionReached(MaskID)
end

function SM_Common_TextMask:IsTextMaskPlayerRevealed(MaskID)
  return self.TextMaskSystem:IsTextMaskPlayerRevealed(MaskID)
end

function SM_Common_TextMask:RegisterTextMaskRevealResult(LuaObject, Callback)
  return self.TextMaskSystem.OnTextMaskRevealResultDelegate:Register(LuaObject, Callback)
end

function SM_Common_TextMask:UnRegisterTextMaskRevealResult(BindID)
  return self.TextMaskSystem.OnTextMaskRevealResultDelegate:UnRegister(BindID)
end

function SM_Common_TextMask:RegisterTextMaskStateChanged(LuaObject, Callback)
  return self.TextMaskSystem.OnTextMaskStateChangedDelegate:Register(LuaObject, Callback)
end

function SM_Common_TextMask:UnRegisterTextMaskStateChanged(BindID)
  return self.TextMaskSystem.OnTextMaskStateChangedDelegate:UnRegister(BindID)
end

function SM_Common_TextMask:GetTextMaskText(MaskID)
  return self.TextMaskSystem:GetTextMaskText(MaskID)
end

function SM_Common_TextMask:GetUnlockConditionTextsByMaskID(MaskID)
  return self.TextMaskSystem:GetUnlockConditionTextsByMaskID(MaskID)
end

function SM_Common_TextMask:GetTextMaskTransID(MaskID)
  return self.TextMaskSystem:GetTextMaskTransID(MaskID)
end

function SM_Common_TextMask:GetTextMaskRevealedTransID(MaskID)
  return self.TextMaskSystem:GetTextMaskRevealedTransID(MaskID)
end

function SM_Common_TextMask:GetTextMaskInfoByTransID(TransID)
  return self.TextMaskSystem:GetTextMaskInfoByTransID(TransID)
end

function SM_Common_TextMask:MustUseAfterUnmaskIndex(TransID)
  return self.TextMaskSystem:MustUseAfterUnmaskIndex(TransID)
end

function SM_Common_TextMask:GetUnlockConditionTableKeyByTransID(TransID)
  return self.TextMaskSystem:GetUnlockConditionTableKeyByTransID(TransID)
end

return SM_Common_TextMask
