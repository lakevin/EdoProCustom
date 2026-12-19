--Glyphra Australis
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddLinkProcedure(c,1)
	Glyphra.AddSummonTrigger(c,id,CATEGORY_SPECIAL_SUMMON,s.target,s.operation,true,EFFECT_FLAG_CARD_TARGET)
	Glyphra.AddMaterialPlacement(c,id)
end
s.listed_series={Glyphra.SET}
function s.filter(c,e,tp)
	return c:IsFaceup() and Glyphra.IsMonsterCard(c) and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_SZONE) and s.filter(chkc,e,tp) end
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingTarget(s.filter,tp,LOCATION_SZONE,0,1,nil,e,tp) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectTarget(tp,s.filter,tp,LOCATION_SZONE,0,1,1,nil,e,tp)
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,g,1,tp,LOCATION_SZONE)
end
function s.operation(e,tp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() and Duel.GetLocationCount(tp,LOCATION_MZONE)>0 then
		Duel.SpecialSummon(tc,0,tp,tp,false,false,POS_FACEUP)
	end
end
