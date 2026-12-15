local c_UMG_Balatro_HandExplanation_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_HandExplanation_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_HandExplanation_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_HandExplanation_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandExplanation_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_HandExplanation_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandExplanation_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_HandExplanation_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_HandExplanation_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Balatro_HandExplanation_Base
