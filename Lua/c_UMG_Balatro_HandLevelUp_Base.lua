local c_UMG_Balatro_HandLevelUp_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_HandLevelUp_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Calculation_Text_Chips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Calculation_Text_Mult_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_HandLevelUp_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_HandLevelUp_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandLevelUp_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_HandLevelUp_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandLevelUp_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_HandLevelUp_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandLevelUp_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_HandLevelUp_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandLevelUp_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_Balatro_HandLevelUp_Base
