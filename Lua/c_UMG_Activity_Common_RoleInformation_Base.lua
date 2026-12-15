local c_UMG_Activity_Common_RoleInformation_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Common_RoleInformation_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_ElementIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Txt_NameTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Activity_Common_RoleInformation_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Common_RoleInformation_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_RoleInformation_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Common_RoleInformation_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_RoleInformation_Base:OnShow Please override this function on Controller")
end

function c_UMG_Activity_Common_RoleInformation_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_RoleInformation_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Activity_Common_RoleInformation_Base:BindEvent_Btn_View_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_RoleInformation_Base:BindEvent_Btn_View_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Activity_Common_RoleInformation_Base
