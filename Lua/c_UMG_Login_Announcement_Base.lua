local c_UMG_Login_Announcement_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Login_Announcement_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    AnnouncementTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AnnouncementContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_refuse_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_refuse_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AnnouncementConfirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_AnnouncementConfirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Login_Announcement_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Login_Announcement_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Login_Announcement_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Login_Announcement_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Login_Announcement_Base:OnShow Please override this function on Controller")
end

function c_UMG_Login_Announcement_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Login_Announcement_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Login_Announcement_Base:BindEvent_Btn_refuse_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Login_Announcement_Base:BindEvent_Btn_refuse_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Login_Announcement_Base:BindEvent_Btn_AnnouncementConfirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Login_Announcement_Base:BindEvent_Btn_AnnouncementConfirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Login_Announcement_Base
