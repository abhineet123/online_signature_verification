function consequent_value=getConsequentValue(antecedent_rules1,antecedent_rules2,consequent_parameters,rule_base)
%UNTITLED4 Summary of this function goes here
%   Detailed explanation goes here
consequent_value=0;
no_of_rules1=size(antecedent_rules1,1);
no_of_rules2=size(antecedent_rules2,1);
antecedent_sum=0;
for i=1:no_of_rules1
    rule1=antecedent_rules1(i,1);
    antecedent1=antecedent_rules1(i,2);
    for j=1:no_of_rules2
        rule2=antecedent_rules2(j,1);
        antecedent2=antecedent_rules2(j,2);
        if(antecedent1<antecedent2)
            min_antecedent=antecedent1;
        else
            min_antecedent=antecedent2;
        end        
        consequent_rule=rule_base(rule1,rule2);
        consequent_mean=consequent_parameters(consequent_rule,2);
        consequent_value=consequent_value+(min_antecedent*consequent_mean);
        antecedent_sum=antecedent_sum+min_antecedent;
    end
end
consequent_value=consequent_value/antecedent_sum;

end

