<template>
    <div :class="$style.container">
        <select
            class="form-control"
            :value="modelValue"
            @change="$emit('update:modelValue', $event.target.value)"
        >
            <option
                v-for="person in persons"
                :key="person.id"
                :value="person.id"
            >
                {{ person.name }}
            </option>
        </select>
    </div>
</template>

<style lang="scss" module>
.container {
}
</style>

<script>
export default {
    props: {
        getModel: {
            type: Function,
            required: true,
        },
        modelValue: {
            type: [String, Number],
            required: true,
        },
    },
    emits: ['update:modelValue'],
    created() {
        this.getModel('/persons?excerpt=true').then(persons => {
            this.persons = [{ id: -1, name: 'All' }].concat(persons);
        });
    },
    data() {
        return {
            persons: [],
        };
    },
    computed: {},
    methods: {},
};
</script>
