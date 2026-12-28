import { API_URL_BASE } from '../request-helpers.js';

import ThumbnailList from '../components/thumbnail-list.vue';

export const imagePreviewContentCallback = (image, getModel) =>
    getModel(`/images/${image.id}/parents`).then(image => {
        const albums = image.albums;
        const persons = image.persons;
        const messages = [];
        if (albums.length > 0) {
            messages.push(`Albums: ${albums.join(', ')}`);
        }
        if (persons.length > 0) {
            messages.push(`Persons: ${persons.join(', ')}`);
        }
        return messages.join('\n');
    });

export const updateItemFavorite = (sendJson, item) => {
    const id = item.id;

    const newValue = !item.is_favorite;
    item.is_favorite = newValue;

    const apiUrl = `${API_URL_BASE}/images/${id}`;

    return sendJson(
        apiUrl,
        'PATCH',
        {
            image: {
                id,
                is_favorite: newValue,
            },
        },
        { preserveCache: true }
    );
};

export function buildImagesIndexVariant(path, name, props = {}) {
    return {
        path,
        name,
        component: ThumbnailList,
        props: route => {
            const defaultProps = {
                showRouteFor: (item, _model) => {
                    return {
                        name: 'imagesShow',
                        params: {
                            id: item.id,
                        },
                    };
                },
                updateItemFavorite,
                itemPreviewContentCallback: imagePreviewContentCallback,
            };
            return Object.assign(defaultProps, props);
        },
    };
}

export const buildYearlyImagesVariant = route => {
    const year = parseInt(route.params.year);
    const previousYear = year - 1;
    const nextYear = year + 1;

    let nextAndPreviousRouteName = 'imagesForYear';
    const nextAndPreviousRouteParams = {};
    if (route.params.person) {
        nextAndPreviousRouteName = 'imagesForYearAndPerson';
        nextAndPreviousRouteParams.person = route.params.person;
    }

    const props = {
        useBigThumbnails: true,
        apiPath: route.path,
        apiItemsCountPath: `${route.path}/count`,
        enableBatchSelectImages: true,
        isPaginated: true,
        enablePersonSelector: true,
        pageTitle: `Images from ${route.params.year}`,
        previousPageLink: {
            text: `Images from ${previousYear}`,
            link: {
                name: nextAndPreviousRouteName,
                params: { ...nextAndPreviousRouteParams, year: previousYear },
            },
        },
        showRouteFor: (item, _model) => {
            return {
                name: 'imagesShow',
                params: {
                    id: item.id,
                },
            };
        },
        slideshowRoute: {
            name: 'imageYearSlideshow',
            params: { year: route.params.year },
        },
        updateItemFavorite,
        itemPreviewContentCallback: imagePreviewContentCallback,
        onPersonSelectorChanged: ($router, params, value) => {
            if (parseInt(value) == -1) {
                $router.push({
                    name: 'imagesForYear',
                    params: {
                        year: params.year,
                    },
                });
            } else {
                $router.push({
                    name: 'imagesForYearAndPerson',
                    params: {
                        year: params.year,
                        person: value,
                    },
                });
            }
        },
    };

    if (year < new Date().getFullYear()) {
        props.nextPageLink = {
            text: `Images from ${nextYear}`,
            link: {
                name: nextAndPreviousRouteName,
                params: { ...nextAndPreviousRouteParams, year: nextYear },
            },
        };
    }

    return props;
};
