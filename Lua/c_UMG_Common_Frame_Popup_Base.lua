local c_UMG_Common_Frame_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Frame_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_Common_Frame_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Frame_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Frame_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Frame_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Frame_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Frame_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Frame_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Frame_Popup_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Frame_Popup_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_Common_Frame_Popup_Base
