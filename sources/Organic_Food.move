module MyModule::OrganicFoodTraceability {
    use aptos_framework::signer;
    use std::string::{Self, String};
    use std::vector;

    /// Struct representing an organic food product in the supply chain
    struct FoodProduct has store, key {
        product_id: u64,           // Unique identifier for the product
        name: String,              // Name of the organic food product
        origin_farm: String,       // Farm where the product originated
        certification_id: String,  // Organic certification identifier
        current_location: String,  // Current location in supply chain
        is_verified: bool,         // Whether the product is verified as organic
        supply_chain_steps: vector<String>, // Track movement through supply chain
    }

    /// Error codes
    const E_PRODUCT_NOT_FOUND: u64 = 1;
    const E_ALREADY_EXISTS: u64 = 2;

    /// Function to register a new organic food product in the system
    public fun register_product(
        owner: &signer, 
        product_id: u64,
        name: String,
        origin_farm: String,
        certification_id: String
    ) {
        let owner_addr = signer::address_of(owner);
        
        // Create initial supply chain step
        let initial_steps = vector::empty<String>();
        vector::push_back(&mut initial_steps, string::utf8(b"Registered at origin farm"));

        let product = FoodProduct {
            product_id,
            name,
            origin_farm,
            certification_id,
            current_location: origin_farm,
            is_verified: true,
            supply_chain_steps: initial_steps,
        };

        move_to(owner, product);
    }

    /// Function to update product location and add supply chain step
    public fun update_supply_chain(
        updater: &signer,
        product_owner: address,
        new_location: String,
        step_description: String
    ) acquires FoodProduct {
        let product = borrow_global_mut<FoodProduct>(product_owner);
        
        // Update current location
        product.current_location = new_location;
        
        // Add new step to supply chain tracking
        vector::push_back(&mut product.supply_chain_steps, step_description);
    }
}