--Glyphra Apprentice
Duel.LoadScript("GlyphraAux.lua")
local s,id=GetID()
function s.initial_effect(c)
	Glyphra.AddHandSummon(c,id,0,0,s.condition)
	Glyphra.AddSummonTrigger(c,id,CATEGORY_SPECIAL_SUMMON|CATEGORY_TOKEN,Glyphra.FragmentTokenTarget,s.tkoperation,false,nil,1)
end
s.listed_names={Glyphra.TOKEN}
s.listed_series={Glyphra.SET}
function s.filter(c)
	return c:IsFaceup() and c:IsSetCard(Glyphra.SET)
end
function s.condition(e,tp)
	return Duel.IsExistingMatchingCard(s.filter,tp,LOCATION_MZONE|LOCATION_SZONE,0,1,nil)
end
function s.tkoperation(e,tp)
	Glyphra.SummonFragmentToken(e,tp,POS_FACEUP_DEFENSE)
end
