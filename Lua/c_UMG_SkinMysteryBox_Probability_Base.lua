local c_UMG_SkinMysteryBox_Probability_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_SkinMysteryBox_Probability_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Probability_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Probability_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Probability_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Probability_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Probability_Base:OnShow Please override this function on Controller")
end

function c_UMG_SkinMysteryBox_Probability_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_SkinMysteryBox_Probability_Base:OnHidden Please override this function on Controller")
end

return c_UMG_SkinMysteryBox_Probability_Base
