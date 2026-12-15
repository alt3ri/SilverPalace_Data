local c_UMG_Common_Frame_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Common_Frame_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.OnBankBtnClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function c_UMG_Common_Frame_Popup:OnUnInitialize()
  self.OnBankBtnClickedDelegate:RemoveAll()
  self.OnBankBtnClickedDelegate = nil
end

function c_UMG_Common_Frame_Popup:OnShow()
end

function c_UMG_Common_Frame_Popup:OnHidden()
  if self.bExitFromKey == true then
    _SP.AudioUtil.PlayAudioAt2DSync(14012, "c_UMG_Common_Frame_Popup:OnHidden")
  end
end

function c_UMG_Common_Frame_Popup:RegisterOnBankBtnClickedDelegate(luaObject, callback, ...)
  return self.OnBankBtnClickedDelegate:Register(luaObject, callback, ...)
end

function c_UMG_Common_Frame_Popup:UnRegisterOnBankBtnClickedDelegate(bindID)
  self.OnBankBtnClickedDelegate:UnRegister(bindID)
end

function c_UMG_Common_Frame_Popup:BindEvent_Btn_Close_OnClicked()
  self.OnBankBtnClickedDelegate:Broadcast()
end

return c_UMG_Common_Frame_Popup
