package com.jmsolutionss.dao;

import com.jmsolutionss.models.Institution;
import java.util.List;

public interface IInstitutionDAO {
    boolean createInstitution(Institution institution);
    List<Institution> getAllInstitutions();
    boolean deleteInstitution(String id);
}
