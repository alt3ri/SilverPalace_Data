local c_UMG_Login_LimitAge_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Login_LimitAge_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LimitAgeTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitAgeContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitAgeButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AnnouncementConfirm_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Login_LimitAge_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Login_LimitAge_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Login_LimitAge_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Login_LimitAge_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Login_LimitAge_Base:OnShow Please override this function on Controller")
end

function c_UMG_Login_LimitAge_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Login_LimitAge_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Login_LimitAge_Base:BindEvent_Btn_AnnouncementConfirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Login_LimitAge_Base:BindEvent_Btn_AnnouncementConfirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Login_LimitAge_Base
