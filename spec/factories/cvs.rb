FactoryBot.define do
  factory :cv do
    user
    title { "My CV" }
    schema_version { 1 }

    # A CV that clears Cvs::CompletenessCheck: one complete item in each of the
    # personalInfo / experience / education / skills / projects sections.
    trait :minimally_complete do
      after(:create) do |cv|
        personal = create(:cv_section, cv: cv, section_type: "personalInfo", title: "Personal Info", position: 0)
        create(:cv_section_item, cv_section: personal, position: 0,
          full_name: "Jane Doe", email: "jane@example.com", phone: "555-0100")

        experience = create(:cv_section, cv: cv, section_type: "experience", title: "Experience", position: 1)
        create(:cv_section_item, cv_section: experience, position: 0,
          company: "Acme", job_title: "Engineer", start_date: "2020-01")

        education = create(:cv_section, cv: cv, section_type: "education", title: "Education", position: 2)
        create(:cv_section_item, cv_section: education, position: 0,
          school: "State University", degree: "BSc Computer Science", start_date: "2016-09")

        skills = create(:cv_section, cv: cv, section_type: "skills", title: "Skills", position: 3)
        create(:cv_section_item, cv_section: skills, position: 0,
          category: "Languages", skills_text: "Ruby, TypeScript")

        projects = create(:cv_section, cv: cv, section_type: "projects", title: "Projects", position: 4)
        create(:cv_section_item, cv_section: projects, position: 0,
          name: "cv-builder", description: "A resume builder")
      end
    end
  end
end
