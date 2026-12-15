local c_UMG_RealtySystem_Inform_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Inform_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Keyboard_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Inform_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Inform_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Inform_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_Inform_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Inform_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_Inform_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Inform_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_Inform_Base:BindEvent_Btn_View_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_Inform_Base:BindEvent_Btn_View_OnClicked Please override this function on Controller")
end

return c_UMG_RealtySystem_Inform_Base
