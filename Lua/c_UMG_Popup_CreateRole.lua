local c_UMG_Popup_CreateRole = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_CreateRole:OnInitialize()
end

function c_UMG_Popup_CreateRole:OnUnInitialize()
end

function c_UMG_Popup_CreateRole:OnShow()
end

function c_UMG_Popup_CreateRole:OnHidden()
end

function c_UMG_Popup_CreateRole:Button_Cancel_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_CreateRole_Base:Button_Cancel_OnButtonClicked Please override this function on Controller")
end

function c_UMG_Popup_CreateRole:Button_Close_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_CreateRole_Base:Button_Close_OnButtonClicked Please override this function on Controller")
end

function c_UMG_Popup_CreateRole:Button_Confirm_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_CreateRole_Base:Button_Confirm_OnButtonClicked Please override this function on Controller")
end

function c_UMG_Popup_CreateRole:Button_Confirm_Disable_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_CreateRole_Base:Button_Confirm_Disable_OnButtonClicked Please override this function on Controller")
end

return c_UMG_Popup_CreateRole
