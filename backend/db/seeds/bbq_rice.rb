# BBQ+Rice Korean BBQ Bowl: the stores listed on bbqrice.com, a checklist built
# for a rice-bowl and grill kitchen, and demo accounts (password "password123").
# Loaded from db/seeds.rb when SEED_BRAND=bbqrice, so the same production guard
# applies. Street addresses and phone numbers aren't published per store, so
# each store carries only its neighborhood; fill in the rest in the app.

organization = Organization.find_or_create_by!(name: "BBQ+Rice Korean BBQ Bowl")

admin = User.find_or_create_by!(email: "admin@bbqrice-inspection.test") do |user|
  user.organization = organization
  user.name = "BBQ+Rice HQ"
  user.role = "admin"
  user.password = "password123"
end

User.find_or_create_by!(email: "inspector@bbqrice-inspection.test") do |user|
  user.organization = organization
  user.name = "Field Inspector"
  user.role = "inspector"
  user.password = "password123"
end

[
  [ "BBQ+Rice Buckhead", "BUCK", "Buckhead, Atlanta, GA" ],
  [ "BBQ+Rice Johns Creek", "JCRK", "Johns Creek, GA" ],
  [ "BBQ+Rice Norcross", "NCRS", "Norcross, GA" ],
  [ "BBQ+Rice Buena Park", "BPRK", "Buena Park, CA" ],
  [ "BBQ+Rice EaHo", "EAHO", "East Hollywood, Los Angeles, CA" ],
  [ "BBQ+Rice Fairfax", "FAIR", "Fairfax" ],
  [ "BBQ+Rice Silver Lake", "SLAK", "Silver Lake, Los Angeles, CA" ],
  [ "BBQ+Rice Studio City", "STCY", "Studio City, Los Angeles, CA" ],
  [ "BBQ+Rice Venice", "VENI", "Venice, Los Angeles, CA" ],
  [ "BBQ+Rice WeHo", "WEHO", "West Hollywood, CA" ],
  [ "BBQ+Rice West LA", "WLA", "West Los Angeles, CA" ]
].each do |name, store_code, address|
  organization.stores.find_or_create_by!(store_code: store_code) do |store|
    store.name = name
    store.address = address
    store.active = true
  end
end

johns_creek = organization.stores.find_by!(store_code: "JCRK")

manager = User.find_or_create_by!(email: "manager@bbqrice-inspection.test") do |user|
  user.organization = organization
  user.name = "Johns Creek Manager"
  user.role = "store_manager"
  user.store = johns_creek
  user.password = "password123"
end
manager.update!(store: johns_creek) if manager.store.nil?

template = organization.inspection_templates.find_or_create_by!(name: "BBQ+Rice Store Inspection") do |inspection_template|
  inspection_template.description = "Food safety, grill line, bowl standards, service and facility for a BBQ+Rice store."
  inspection_template.version = 1
  inspection_template.active = true
end

# Each question: [title, requirement shown to the inspector, photo required?, comment required?]
category_data = {
  "Food Safety & Temperatures" => {
    weight: 30,
    questions: [
      [ "Raw meat cold holding", "Bulgogi, chicken and pork held at 41°F or below; raw meat stored below ready-to-eat food.", true, false ],
      [ "Marinade labels and dates", "Every marinated protein labeled with item, prep date and use-by; nothing past its date.", true, false ],
      [ "Chicken cook temperature", "Probe a chicken from the grill: 165°F or above. Note the reading.", false, true ],
      [ "Rice hot holding", "Rice in the warmer at 135°F or above; cooked rice not held past the store's time limit.", false, true ],
      [ "Cooling log", "Rice and cooked proteins cooled from 135°F to 70°F within 2 hours and to 41°F within 6, logged.", false, false ],
      [ "Sanitizer and handwashing", "Sanitizer buckets at the right strength (test strip); hand sinks stocked with soap and towels.", false, false ],
      [ "Raw and ready-to-eat separated", "Separate cutting boards, tongs and gloves for raw meat versus kimchi, salads and toppings.", false, false ]
    ]
  },
  "Grill & Kitchen Line" => {
    weight: 25,
    questions: [
      [ "Grill and flat-top", "Grill surfaces scraped and clean, grease trays emptied, no heavy carbon build-up.", true, false ],
      [ "Hood and filters", "Hood filters free of dripping grease; hood cleaning tag current.", false, false ],
      [ "Rice cookers and warmers", "Rice cookers and warmers clean inside and out; lids closed.", false, false ],
      [ "Sauce station", "Spicy mayo, black pepper and spicy sauces labeled, dated and kept cold where required.", true, false ],
      [ "Prep and FIFO", "Walk-in and reach-ins organized first in, first out; nothing stored on the floor.", false, false ]
    ]
  },
  "Bowl Quality & Recipe Standards" => {
    weight: 25,
    questions: [
      [ "Bulgogi bowl build", "Rice, bulgogi and toppings portioned and plated to the bowl spec.", true, false ],
      [ "Chicken bowl build", "Black pepper, spicy mayo or spicy chicken bowl portioned and sauced to spec.", true, false ],
      [ "Rice quality", "Rice cooked through, not dry or mushy, served hot.", false, false ],
      [ "Toppings freshness", "Green onion, sesame, kimchi and side items fresh, colorful and within date.", false, false ],
      [ "To-go and online orders", "Online and delivery orders sealed, labeled, with sauces and utensils; pickup shelf tidy.", true, false ]
    ]
  },
  "Service & Dining Room" => {
    weight: 10,
    questions: [
      [ "Greeting and order accuracy", "Guests greeted; tickets checked against bowls before handing off.", false, false ],
      [ "Ticket time", "Bowls out within the store's target time at the observed rush.", false, true ],
      [ "Dining room and tables", "Tables, chairs, condiment area and trash cans clean and stocked.", false, false ],
      [ "Menu board and signage", "Menu board lit and current; prices and specials correct.", false, false ]
    ]
  },
  "Facility & Safety" => {
    weight: 10,
    questions: [
      [ "Restroom", "Restroom clean and stocked with soap, paper towels and toilet paper.", false, false ],
      [ "Fire suppression and extinguishers", "Hood suppression and K-class extinguisher tags current; exits clear.", false, false ],
      [ "Pest control", "No signs of pests; latest pest service report on file.", false, false ],
      [ "Back door and dumpster", "Back door closed, dumpster area clean and lids shut.", false, false ]
    ]
  }
}

category_data.each_with_index do |(name, data), category_index|
  category = template.inspection_categories.find_or_create_by!(name: name) do |inspection_category|
    inspection_category.weight = data[:weight]
    inspection_category.position = category_index + 1
  end

  data[:questions].each_with_index do |(title, description, photo_required, comment_required), question_index|
    category.inspection_questions.find_or_create_by!(title: title) do |question|
      question.description = description
      question.max_score = 5
      question.weight = 1
      question.required = true
      question.photo_required = photo_required
      question.comment_required = comment_required
      question.position = question_index + 1
    end
  end
end

puts "Seeded BBQ+Rice: #{organization.stores.count} stores, #{organization.users.count} users, " \
     "#{template.inspection_questions.count} checklist items (admin #{admin.email})."
