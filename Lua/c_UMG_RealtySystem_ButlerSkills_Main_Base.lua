local c_UMG_RealtySystem_ButlerSkills_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_ButlerSkills_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ButlerSkills_Progress_Info_Text_Progess_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButlerSkills_Progress_Info_Text_Tag_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ButlerSkills_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_ButlerSkills_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ButlerSkills_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_ButlerSkills_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ButlerSkills_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_ButlerSkills_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_ButlerSkills_Main_Base:OnHidden Please override this function on Controller")
end

return c_UMG_RealtySystem_ButlerSkills_Main_Base
