local c_UMG_Popup_Dialog_Dev_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_Dialog_Dev_Base:OnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_Dialog_Dev_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Popup_Dialog_Dev_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_Dialog_Dev_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Popup_Dialog_Dev_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Popup_Dialog_Dev_Base:OnShow Please override this function on Controller")
end

function c_UMG_Popup_Dialog_Dev_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Popup_Dialog_Dev_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Popup_Dialog_Dev_Base:Button_Cancel_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_Dialog_Dev_Base:Button_Cancel_OnButtonClicked Please override this function on Controller")
end

function c_UMG_Popup_Dialog_Dev_Base:Button_Confirm_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_Dialog_Dev_Base:Button_Confirm_OnButtonClicked Please override this function on Controller")
end

function c_UMG_Popup_Dialog_Dev_Base:Button_Close_OnButtonClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_Dialog_Dev_Base:Button_Close_OnButtonClicked Please override this function on Controller")
end

return c_UMG_Popup_Dialog_Dev_Base
