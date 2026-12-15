local c_UMG_GuideUI_Toast_GuideBar_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_Toast_GuideBar_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Guideui_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Progress_Bar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Progress_Bar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GuideUI_Toast_GuideBar_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_Toast_GuideBar_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Toast_GuideBar_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_Toast_GuideBar_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Toast_GuideBar_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideUI_Toast_GuideBar_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideUI_Toast_GuideBar_Base:OnHidden Please override this function on Controller")
end

return c_UMG_GuideUI_Toast_GuideBar_Base
