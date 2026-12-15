local c_UMG_Common_QAGMEntrance_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_QAGMEntrance_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_OpenQAGM_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_OpenQAGM_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_OpenQAGM_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_OpenQAGM_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_OpenQAGM_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_QAGMEntrance_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_QAGMEntrance_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_QAGMEntrance_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnHovered Please override this function on Controller")
end

function c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnReleased Please override this function on Controller")
end

function c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnPressed Please override this function on Controller")
end

function c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_QAGMEntrance_Base:BindEvent_Button_OpenQAGM_OnClicked Please override this function on Controller")
end

return c_UMG_Common_QAGMEntrance_Base
